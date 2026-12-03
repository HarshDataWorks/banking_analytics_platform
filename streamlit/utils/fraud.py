"""
Diagnostic-phase fraud scoring — a direct port of
`03_python_notebooks/02_diagnostic_analysis.ipynb` Section 3 (the exact same
four rules, in the exact same order, with the exact same thresholds). Nothing
here is new logic; this module loads from CSV via `utils.data_loader` so the
app runs self-contained without a Snowflake connection.

Standing constraint, carried over from the diagnostic phase and never
relaxed: percentiles, ratios, group averages, and plain counts only. No
z-scores, no p-values, no ANOVA, no regression here — a transaction's
`derived_fraud_score` is just how many of the 4 rules it breaks (0-4),
counted, not weighted or modeled.
"""

import numpy as np
import pandas as pd
import streamlit as st

from utils.data_loader import load_transactions, load_merchants


def _count_nearby_transactions(times_ns: np.ndarray, window_minutes: int = 10) -> np.ndarray:
    """For every transaction in a single account's sorted history (int64 ns),
    count how many of that SAME account's transactions happened within
    `window_minutes` before or after it (inclusive of itself)."""
    window = np.int64(window_minutes) * np.int64(60 * 1_000_000_000)
    lo = np.searchsorted(times_ns, times_ns - window, side="left")
    hi = np.searchsorted(times_ns, times_ns + window, side="right")
    return (hi - lo).astype(np.int32)


def _count_recent_distinct_merchants(
    times_ns: np.ndarray, merch_codes: np.ndarray, window_days: int = 30
) -> np.ndarray:
    """For every transaction in a single account's sorted history, count how many
    DISTINCT merchants that account used in the trailing `window_days` days."""
    n = len(times_ns)
    window = np.int64(window_days) * np.int64(86_400 * 1_000_000_000)
    lo = np.searchsorted(times_ns, times_ns - window, side="left")
    out = np.empty(n, dtype=np.int32)
    counts: dict[int, int] = {}
    left = 0
    distinct = 0
    for right in range(n):
        m_in = int(merch_codes[right])
        prev_c = counts.get(m_in, 0)
        if prev_c == 0:
            distinct += 1
        counts[m_in] = prev_c + 1

        target_left = int(lo[right])
        while left < target_left:
            m_out = int(merch_codes[left])
            new_c = counts[m_out] - 1
            if new_c == 0:
                del counts[m_out]
                distinct -= 1
            else:
                counts[m_out] = new_c
            left += 1

        out[right] = distinct
    return out


@st.cache_data(show_spinner="Scoring 1,000,000 transactions for fraud risk (cached after first run)...")
def compute_fraud_scores() -> pd.DataFrame:
    base_tx = load_transactions()
    merchants = load_merchants()[["merchant_id", "city"]].rename(columns={"city": "merchant_city"})

    # Merge merchants once, then sort once deterministically by account, timestamp, and ID
    transactions = base_tx.merge(merchants, on="merchant_id", how="left")
    transactions = transactions.sort_values(
        ["account_id", "transaction_date", "transaction_id"], kind="mergesort"
    ).reset_index(drop=True)

    # --- Rule 1: Amount anomaly — more than double this account's own average spend ---
    acc_avg_amt = transactions.groupby("account_id", sort=False)["amount_usd"].transform("mean")
    ratio_to_own_avg = transactions["amount_usd"] / acc_avg_amt
    transactions["flag_amount_anomaly"] = (ratio_to_own_avg > 2.0).astype(np.int8)

    # Identify contiguous account slices once on the sorted frame
    acc_codes, _ = pd.factorize(transactions["account_id"], sort=False)
    splits = np.flatnonzero(np.diff(acc_codes)) + 1
    starts = np.concatenate(([0], splits))
    ends = np.concatenate((splits, [len(acc_codes)]))

    times_ns = transactions["transaction_date"].to_numpy(dtype="datetime64[ns]").view(np.int64)
    merch_codes, _ = pd.factorize(transactions["merchant_id"], sort=False)

    # --- Rule 2: Velocity anomaly — 3+ transactions within ±10 minutes ---
    nearby_counts = np.empty(len(transactions), dtype=np.int32)
    # --- Rule 3: Merchant-diversity anomaly — 3+ distinct merchants in trailing 30 days ---
    diversity_counts = np.empty(len(transactions), dtype=np.int32)
    for s, e in zip(starts, ends):
        t_slice = times_ns[s:e]
        nearby_counts[s:e] = _count_nearby_transactions(t_slice, window_minutes=10)
        diversity_counts[s:e] = _count_recent_distinct_merchants(t_slice, merch_codes[s:e], window_days=30)

    transactions["flag_velocity_anomaly"] = (nearby_counts >= 3).astype(np.int8)
    transactions["flag_merchant_diversity_anomaly"] = (diversity_counts >= 3).astype(np.int8)

    # --- Rule 4: Geo improbability — different city than previous transaction, within 60 min ---
    same_account = transactions["account_id"].eq(transactions["account_id"].shift(1))
    prev_city = transactions["merchant_city"].shift(1)
    gap_minutes = (
        transactions["transaction_date"] - transactions["transaction_date"].shift(1)
    ).dt.total_seconds() / 60.0
    transactions["flag_geo_improbability"] = (
        same_account
        & (gap_minutes <= 60)
        & transactions["merchant_city"].notna()
        & prev_city.notna()
        & (transactions["merchant_city"] != prev_city)
    ).astype(np.int8)

    # --- Composite score: plain count of the 4 rules (0-4), no weights ---
    flag_columns = [
        "flag_amount_anomaly",
        "flag_velocity_anomaly",
        "flag_merchant_diversity_anomaly",
        "flag_geo_improbability",
    ]
    transactions["derived_fraud_score"] = transactions[flag_columns].sum(axis=1).astype(np.int8)
    transactions["fraud_tier"] = np.select(
        [transactions["derived_fraud_score"] == 0, transactions["derived_fraud_score"] == 1],
        ["Low", "Medium"],
        default="High",
    )

    keep_cols = [
        "transaction_id", "account_id", "merchant_id", "amount_usd", "transaction_date",
        "hour", "day_of_week", "transaction_month", "date_logic_flag",
        "flag_amount_anomaly", "flag_velocity_anomaly",
        "flag_merchant_diversity_anomaly", "flag_geo_improbability",
        "derived_fraud_score", "fraud_tier",
    ]
    return transactions[keep_cols]


@st.cache_data(show_spinner=False)
def fraud_rejected_rules_evidence() -> dict:
    """Re-derives the two negative findings from `02_diagnostic_analysis.ipynb`
    Section 3.2 and 3.3 — the time-of-day rule that was tried and rejected,
    and the velocity rule's near-zero hit rate explained by typical gap size.
    Kept separate from the main scoring function since these never feed
    `derived_fraud_score` — they're evidence for *why* two rules aren't used."""
    transactions = load_transactions()
    hour_counts = transactions["hour"].value_counts().sort_index()
    would_flag_oddhour = transactions["hour"].between(0, 4).sum()

    sorted_tx = transactions.sort_values(
        ["account_id", "transaction_date", "transaction_id"], kind="mergesort"
    )
    same_acc = sorted_tx["account_id"].eq(sorted_tx["account_id"].shift(1))
    gap_minutes = (
        sorted_tx["transaction_date"].diff().where(same_acc).dt.total_seconds() / 60.0
    )
    return {
        "hour_counts": hour_counts,
        "oddhour_flagged": int(would_flag_oddhour),
        "oddhour_pct": 100 * would_flag_oddhour / len(transactions),
        "median_gap_minutes": float(gap_minutes.median()),
        "median_gap_days": float(gap_minutes.median() / (60 * 24)),
    }
