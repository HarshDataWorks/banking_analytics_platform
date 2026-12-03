# Banking Analytics Platform — End-to-End Risk, Fraud & Portfolio Analytics

[![Python](https://img.shields.io/badge/Python-3.11%2B-3776AB?logo=python&logoColor=white)](https://www.python.org/)
[![SQL](https://img.shields.io/badge/SQL-Snowflake-29B5E8?logo=snowflake&logoColor=white)](02_sql_snowflake/)
[![Notebooks](https://img.shields.io/badge/Notebooks-Databricks%20%2F%20Jupyter-FF3621?logo=databricks&logoColor=white)](03_python_notebooks/)
[![Power BI](https://img.shields.io/badge/BI-Power%20BI-F2C811?logo=powerbi&logoColor=black)](04_powerbi_dashboard/Banking_Dataset_Dashboard.pdf)
[![Streamlit App](https://static.streamlit.io/badges/streamlit_badge_black_white.svg)](https://banking-analytics-application-hks.streamlit.app/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

An end-to-end banking data analytics portfolio project spanning **Snowflake SQL auditing & cleaning**, **Python exploratory, diagnostic, and predictive modeling**, **Power BI executive reporting**, and a **9-page live interactive Streamlit application** across a **1,260,500-row** relational retail/commercial banking dataset.

Live Streamlit Demo: **[banking-analytics-application-hks.streamlit.app](https://banking-analytics-application-hks.streamlit.app/)**

---

## Executive Snapshot

| Metric | Verified Value | Notes |
|---|---:|---|
| Total Dataset Size | **1,260,500 rows** | 7 relational CSV tables (`01_data/`), zero NULL values |
| Customers | **50,000** | `50.83%` (`25,414`) in Poor credit band (`300–579`); `22.32%` hold zero accounts |
| Accounts & Total AUM | **75,000 / \$7.51B** | Split evenly across Checking, Savings, and Business (`~$100.2K` mean balance) |
| Branch Network | **500 branches** | `18–1,314` accounts per branch; `494` unique `branch_name` values |
| Payment Cards | **100,000 cards** | Split ~50/50 Debit vs Credit; expirations `2025-01-01` to `2032-12-31` |
| Loan Portfolio | **30,000 / \$4.50B** | Mean `$150,089`, interest rate `2.0%–15.0%` (mean `8.51%`) |
| Transactions (`2019–2025`) | **1,000,000** | `$1.02–$9,999.98` per txn (median `$4,999.98`, `~$5.00B` cumulative volume) |
| Merchants | **5,000** | `4,313` distinct cities (`86.3%`); top 20 merchants represent `0.50%` of spend |
| Flagged Transactions | **46,384 (`4.64%`)** | CSV-minute evaluation: `45,954` Medium (1 rule) + `430` High (2–3 rules) |
| Loan Default Model (`smf.logit`) | **Test AUC `0.9278`** | Cutoff `0.22`, Test Accuracy `83.1%`, top test decile `86.1%` high-risk rate |

---

## Architecture & Pipeline

```mermaid
flowchart LR
    A["Raw CSV Data (01_data/, 1.26M rows)"] --> B["Snowflake SQL (02_sql_snowflake/)"]
    B --> C["Python Notebooks (03_python_notebooks/)"]
    B --> D["Power BI Report (04_powerbi_dashboard/)"]
    A --> E["Streamlit App (streamlit/, CSV Live Compute)"]
    C --> F["Charts & Deliverables (images/, 05_reports/)"]
```

1. **Data Layer ([01_data/](01_data/README.md))** — All 7 relational tables shipped as UTF-8 CSVs. `transactions.csv` (`~77.8 MB`) is split cleanly into `transactions_part1.csv` through `transactions_part4.csv` (`< 20 MB` each) so every file stays well under GitHub's 50 MB warning threshold.
2. **SQL Layer ([02_sql_snowflake/](02_sql_snowflake/))** — Audited every primary key, foreign key, distribution, and temporal consistency check ([01_data_auditing.sql](02_sql_snowflake/01_data_auditing.sql)), materialized non-destructive flag columns (`date_logic_flag`, `city_country_synthetic_flag`) ([02_data_cleaning.sql](02_sql_snowflake/02_data_cleaning.sql)), and computed portfolio KPIs ([03_sql_eda.sql](02_sql_snowflake/03_sql_eda.sql)).
3. **Python Analytics & Modeling ([03_python_notebooks/](03_python_notebooks/))** — Three Databricks/Jupyter notebooks supporting both **offline CSV execution (`USE_SNOWFLAKE = False`)** and live Snowflake Cloud credentials (`USE_SNOWFLAKE = True`).
4. **Business Intelligence ([04_powerbi_dashboard/](04_powerbi_dashboard/Banking_Dataset_Dashboard.pdf) & [05_reports/](05_reports/))** — Static 4-page Power BI export (`.pdf`) plus First and Final stakeholder presentation decks (`.pptx`).
5. **Interactive Web Application ([streamlit/](streamlit/README.md))** — 9-page live-computed Streamlit app reproducing the entire analytical, fraud-scoring, and default-modeling workflow from raw CSVs without requiring a database server.

---

## Repository Structure

```
.
├── 01_data/                              # 7 banking tables as CSVs (transactions split into 4 parts)
│   ├── README.md                         # Schema inventory & Python/PowerShell reassembly guide
│   ├── customers.csv                     # 50,000 rows
│   ├── accounts.csv                      # 75,000 rows
│   ├── cards.csv                         # 100,000 rows
│   ├── loans.csv                         # 30,000 rows
│   ├── merchants.csv                     # 5,000 rows
│   ├── branches.csv                      # 500 rows
│   └── transactions_part[1-4].csv        # 1,000,000 rows total
├── 02_sql_snowflake/                     # Snowflake SQL auditing, cleaning & EDA scripts
│   ├── 01_data_auditing.sql              # PK/FK integrity, distributions, anomaly & edge-case checks
│   ├── 02_data_cleaning.sql              # Non-destructive PK/FK constraints & disclosure flags
│   └── 03_sql_eda.sql                    # 6-area portfolio KPI & aggregation queries
├── 03_python_notebooks/                  # Databricks / Jupyter notebooks (CSV fallback enabled)
│   ├── 01_descriptive_eda.ipynb          # Portfolio profiling across all 7 tables (20 visuals)
│   ├── 02_diagnostic_analysis.ipynb      # 4-rule fraud scoring & root-cause diagnostics (2 visuals)
│   └── 03_predictive_analysis.ipynb      # Statsmodels Logit default model + odds/deciles (2 visuals)
├── 04_powerbi_dashboard/                 # Static Power BI dashboard export
│   └── Banking_Dataset_Dashboard.pdf     # 4-page exported Power BI report
├── 05_reports/                           # Stakeholder PowerPoint deliverables
│   ├── Banking_Dataset_Analysis_First_Deliverable.pptx
│   └── PRP_Project2_Final_Deliverable_Presentation.pptx
├── images/
│   ├── dashboards/                       # 4 Power BI dashboard screenshots (01..04)
│   └── notebooks/                        # 24 PNG charts extracted from the notebooks (01..24)
├── streamlit/                            # Self-contained 9-page Streamlit web application
│   ├── streamlit_app.py                  # Home page & project narrative
│   ├── pages/                            # Descriptive, Diagnostic, Predictive, 4 Dashboards, Data Quality
│   ├── utils/                            # data_loader.py, fraud.py, model.py, style.py
│   ├── data/                             # Bundled CSVs for standalone Streamlit Cloud deployment
│   └── README.md
├── LICENSE
└── requirements.txt                      # Root dependencies for running notebooks locally
```

---

## Key Analytical Findings & Data Quality Disclosures

### 1. Radical Transparency — Flag, Never Delete

Roughly half of transactional and child entity records precede their parent creation timestamp:

| Table | Affected Rows | % of Table | Disclosure Flag |
|---|---:|---:|---|
| `accounts` (`open_date < customer.created_at`) | **37,408 / 75,000** | `49.88%` | `date_logic_flag` |
| `loans` (`start_date < customer.created_at`) | **15,069 / 30,000** | `50.23%` | `date_logic_flag` |
| `transactions` (`transaction_date < account.open_date`) | **501,669 / 1,000,000** | `50.17%` | `date_logic_flag` |

- **Design principle:** Every impossible timeline is preserved and flagged (`date_logic_flag`) rather than deleted, because no ground-truth correction exists and dropping 50% of records would distort portfolio aggregates.
- **Engineered / synthetic fields disclosed throughout:**
  - `accounts.branch_id` was assigned via seeded (`seed=42`) lognormal weighting (`sigma=0.6`) across all `500` branches because `branches` had zero incoming links in the raw schema (`branch_id` range `18–1,314` accounts).
  - `branches.city` and `branches.country` (`100% "USA"`) are flagged via `city_country_synthetic_flag = TRUE`. Note also that `5` `branch_name` values repeat across `11` distinct `branch_id`s (`494` unique names / `500` IDs), so charts in the Streamlit app key on `branch_id` / disambiguated `branch_label`.
  - `customers.city` spans `25,169` distinct cities across `50,000` customers (`50.3%` unique, largest city holds only `51` customers); `3,373` emails are reused across `7,600` rows.

### 2. "The Independence Story"

Exploratory and correlation checks reveal that core financial attributes in the underlying dataset were generated independently rather than from underlying risk drivers:
- `corr(credit_score, loan_amount) = -0.0004`, `corr(credit_score, interest_rate) = +0.0041`, `corr(loan_amount, interest_rate) = -0.0045`.
- Average loan amount (`$148.7K–$151.1K`) and average interest rate (`8.39%–8.64%`) remain virtually flat across all five credit bands from Poor (`300–579`) through Exceptional (`800–850`).
- Average account balance (`~$100.2K`) is uniform across Checking (`$100,147.97`), Savings (`$100,242.42`), and Business (`$100,154.94`).
- Consequently, supervised modeling uses a transparently disclosed, domain-rule target (`derived_default_risk_flag`), while fraud remains strictly a rule-based diagnostic score (`derived_fraud_score`).

### 3. Diagnostic Fraud Scoring (`02_diagnostic_analysis.ipynb` & `streamlit/utils/fraud.py`)

Because the dataset contains no ground-truth fraud label, transactions are evaluated using four explainable rules (`derived_fraud_score` in `0–4`, un-weighted count):

| Rule | Definition | CSV Minute Precision (`HH:MM`) | Snowflake Timestamp (`HH:MM:SS`) |
|---|---|---:|---:|
| **Rule 1 — Amount Anomaly** | `amount_usd > 2.0 × account_avg` | **35,666** (`3.57%`) | **35,666** (`3.57%`) |
| **Rule 2 — Velocity Anomaly** | `3+` txns within `±10 min` on same account | **0** (`0.00%`) | **0** (`0.00%`) |
| **Rule 3 — Merchant Diversity** | `3+` distinct merchants in trailing 30 days | **10,944** (`1.09%`) | **10,944** (`1.09%`) |
| **Rule 4 — Geo Improbability** | Different merchant city within `<= 60 min` | **205** (`0.02%`) | **202** (`0.02%`) |
| **Total Flagged (`Medium + High`)** | Score `>= 1` (`1 = Medium`, `2+ = High`) | **46,384** (`45,954 Med / 430 High`) | **46,382** (`45,953 Med / 429 High`) |

*Note on negative evidence:* An `00:00–04:59` odd-hour rule was explicitly tested and rejected because transaction counts are uniform across all 24 hours (`41,167–42,093/hr`), meaning midnight–5 AM would falsely flag **209,683** (`20.97%`) transactions. Velocity hits `0` because the median inter-transaction gap within an account is **122.3 days** (`176,139` minutes). Notice the minor 3-row Rule 4 difference (`205` vs `202`) arises because CSV transaction exports use minute resolution (`DD-MM-YYYY HH:MM`), whereas Snowflake timestamps included seconds.

### 4. Predictive Loan Default Risk Model (`03_predictive_analysis.ipynb` & `streamlit/utils/model.py`)

- **Constructed target (`derived_default_risk_flag`):** `(credit_score < 580) & ((loan_amount > P75) | (interest_rate > P75))`, yielding **6,653 / 30,000 (`22.18%`)** positive rows (`P75 loan_amount = $224,719.09`, `P75 interest_rate = 11.77%`).
- **Feature selection & collinearity (Somers' D cutoff `0.20` + VIF):**
  - `tenure_at_origination_years` scored `Somers' D = 0.005` (`p = 0.666` in Model 1) and was eliminated.
  - `loan_to_credit_ratio` (`VIF = 12.78`, `LOAN_AMOUNT VIF = 10.31`) introduced severe structural multicollinearity and was dropped, reducing all final VIFs to **`1.00`**.
- **Final Model 3 (`derived_default_risk_flag ~ credit_score + loan_amount + interest_rate`, `smf.logit`):**
  - **Train AUC:** `0.9296` | **Test AUC:** `0.9278` (minimal generalization gap)
  - **Optimal Probability Cutoff (`max(TPR + Specificity)`):** `0.22` | **Train Acc:** `83.8%` | **Test Acc:** `83.1%`
  - **Odds Ratios:** `1.97x` higher odds per 50-point `credit_score` drop; `1.18x` per `+$10,000` loan amount; `1.47x` per `+1pp` interest rate.
  - **Test Decile Rank-Ordering:** Top riskiest decile captures **`775 / 900` (`86.1%`)** positive-class concentration; bottom 3 deciles capture `0 / 2,700` (`0.0%`). *(The Streamlit app additionally moves 1%/99% predictor winsorization, Somers' D, VIF, and decile validation strictly inside the stratified train/test boundary to prevent test leakage.)*

---

## Visual Showcase

### Power BI Executive & Operational Dashboards (`images/dashboards/`)

| Branch Operations | Credit Risk |
|:---:|:---:|
| ![Branch Operations Dashboard](images/dashboards/01_branch_operations.png) | ![Credit Risk Dashboard](images/dashboards/02_credit_risk.png) |

| Fraud & Compliance | Executive Overview |
|:---:|:---:|
| ![Fraud and Compliance Dashboard](images/dashboards/03_fraud_compliance.png) | ![Executive Overview Dashboard](images/dashboards/04_executive_overview.png) |

### Highlighted Analytical Charts (`images/notebooks/`)

| Credit Score Skew (50.8% Poor) | Loan Amount vs Interest Rate (r ≈ 0) |
|:---:|:---:|
| ![Credit Score Distribution](images/notebooks/01_credit_score_distribution.png) | ![Loan Amount vs Interest Rate Scatter](images/notebooks/11_interest_rate_and_loan_scatter.png) |

| Flat Hourly Volume (Odd-Hour Check) | Fraud Risk Tier Distribution (Log Scale) |
|:---:|:---:|
| ![Hourly Transaction Distribution](images/notebooks/21_hourly_transactions_odd_hour_check.png) | ![Fraud Risk Tiers](images/notebooks/22_fraud_tier_counts_log_scale.png) |

| Predictor Correlation Matrix | Default Probability Distribution |
|:---:|:---:|
| ![Correlation Heatmap](images/notebooks/23_predictive_feature_correlation_heatmap.png) | ![Predicted Probability Distribution](images/notebooks/24_predicted_probability_distribution.png) |

<details>
<summary><strong>Expand to view all 18 additional EDA & portfolio charts (images/notebooks/)</strong></summary>

| Chart | Preview | Chart | Preview |
|---|---|---|---|
| `02_customer_tenure_cohorts.png` | ![Customer Tenure](images/notebooks/02_customer_tenure_cohorts.png) | `03_top_20_customer_cities.png` | ![Top Cities](images/notebooks/03_top_20_customer_cities.png) |
| `04_accounts_per_customer.png` | ![Accounts per Customer](images/notebooks/04_accounts_per_customer.png) | `05_balance_by_account_type.png` | ![Balance by Type](images/notebooks/05_balance_by_account_type.png) |
| `06_monthly_accounts_and_balance_trend.png` | ![Monthly Account Trend](images/notebooks/06_monthly_accounts_and_balance_trend.png) | `07_branch_aum_pareto_top30.png` | ![Branch AUM Pareto](images/notebooks/07_branch_aum_pareto_top30.png) |
| `08_card_type_split.png` | ![Card Type Split](images/notebooks/08_card_type_split.png) | `09_card_expiration_windows.png` | ![Card Expiration Windows](images/notebooks/09_card_expiration_windows.png) |
| `10_loan_amount_distribution.png` | ![Loan Amount Distribution](images/notebooks/10_loan_amount_distribution.png) | `12_loan_terms_by_credit_band.png` | ![Loan Terms by Credit Band](images/notebooks/12_loan_terms_by_credit_band.png) |
| `13_loan_originations_monthly_quarterly.png` | ![Loan Originations Monthly](images/notebooks/13_loan_originations_monthly_quarterly.png) | `14_loan_originations_yearly.png` | ![Loan Originations Yearly](images/notebooks/14_loan_originations_yearly.png) |
| `15_weekly_monthly_transaction_volume.png` | ![Transaction Volume](images/notebooks/15_weekly_monthly_transaction_volume.png) | `16_transaction_activity_heatmap.png` | ![Transaction Heatmap](images/notebooks/16_transaction_activity_heatmap.png) |
| `17_transaction_amount_distribution.png` | ![Transaction Amount Distribution](images/notebooks/17_transaction_amount_distribution.png) | `18_top_20_merchants_by_value.png` | ![Top 20 Merchants](images/notebooks/18_top_20_merchants_by_value.png) |
| `19_branch_size_distribution.png` | ![Branch Size Distribution](images/notebooks/19_branch_size_distribution.png) | `20_deposits_vs_attributed_loans_top20.png` | ![Deposits vs Attributed Loans](images/notebooks/20_deposits_vs_attributed_loans_top20.png) |

</details>

---

## How to Run Locally

### Option 1 — Run the Interactive Streamlit Web App (Recommended)

```bash
cd streamlit
pip install -r requirements.txt
streamlit run streamlit_app.py
```

Open `http://localhost:8501`. All 7 tables load locally from `streamlit/data/` with `st.cache_data` caching.

### Option 2 — Run the Python Notebooks Offline (CSV Fallback Mode)

```bash
pip install -r requirements.txt
jupyter notebook 03_python_notebooks/
```

Every notebook defaults to `USE_SNOWFLAKE = False`, reading directly from `../01_data/`. To run against Snowflake inside Databricks instead, install `snowflake-connector-python[pandas]`, set `USE_SNOWFLAKE = True`, replace `<snowflake_url>` with your Snowflake account URL, and configure Databricks secret scope `prp-project` (`sf-user`, `sf-password`).

### Option 3 — Reproduce the Snowflake SQL Pipeline

1. Load the 7 tables from `01_data/` (`customers`, `accounts`, `cards`, `loans`, `merchants`, `branches`, `transactions`) into `PRP_Project2.PUBLIC` in Snowflake (recombine `transactions_part[1-4].csv` first or append all 4 CSVs into `transactions`).
2. Execute the SQL scripts in order inside a Snowflake worksheet:
   - `02_sql_snowflake/01_data_auditing.sql`
   - `02_sql_snowflake/02_data_cleaning.sql`
   - `02_sql_snowflake/03_sql_eda.sql`

---

## Tech Stack

- **Data Warehousing & Auditing:** Snowflake SQL
- **Analytics, Feature Engineering & Modeling:** Python 3.11+, `pandas`, `numpy`, `statsmodels`, `patsy`, `scikit-learn`, `matplotlib`, `seaborn` (authored in Databricks)
- **Web Application:** Streamlit, Plotly (`streamlit >= 1.32`)
- **Business Intelligence & Reporting:** Power BI Desktop (PDF export), PowerPoint

---

## Author & License

- **Author:** Harsh Kumar Sharma ([HarshDataWorks](https://github.com/HarshDataWorks))
- **License:** [MIT License](LICENSE) — Built exclusively on synthetic banking data; no real customer PII or financial records are included.
