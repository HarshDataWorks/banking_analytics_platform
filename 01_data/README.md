# Dataset — Synthetic Banking Dataset (7 Tables, 1,260,500 Rows)

All seven relational tables from the synthetic banking dataset are included in this directory as plain CSVs (`UTF-8` encoded).

## Table Inventory & Schema Summary

| File | Rows | Columns | Primary Key | Foreign Keys | Notes |
|---|---:|---:|---|---|---|
| `customers.csv` | 50,000 | 7 | `customer_id` | — | `credit_score` (300–850; 50.8% Poor `<580`); `25,169` distinct cities; `3,373` emails reused across `7,600` rows. |
| `accounts.csv` | 75,000 | 6 | `account_id` | `customer_id`, `branch_id` | `account_type` (`Checking`, `Savings`, `Business`); `branch_id` synthetically assigned (seed=42, lognormal sigma=0.6); `49.9%` have `open_date < customer.created_at`. |
| `cards.csv` | 100,000 | 4 | `card_id` | `account_id` | `card_type` (`Debit`, `Credit`); `expiration_date` ranges `2025-01-01` to `2032-12-31` (no active/closed status field). |
| `loans.csv` | 30,000 | 5 | `loan_id` | `customer_id` | `loan_amount` (`$1,010.16–$299,975.47`), `interest_rate` (`2.0%–15.0%`); `50.2%` have `start_date < customer.created_at`. |
| `merchants.csv` | 5,000 | 3 | `merchant_id` | — | `merchant_name`, `city`. |
| `branches.csv` | 500 | 5 | `branch_id` | — | `branch_name` (`494` unique across `500` rows — `5` names duplicated), `manager_name`, `city`, `country` (100% `"USA"`, synthetic/borrowed). |
| `transactions_part1.csv` .. `transactions_part4.csv` | 1,000,000 | 5 | `transaction_id` | `account_id`, `merchant_id` | Timestamps `DD-MM-YYYY HH:MM` across `2019-01-01` to `2025-12-31`; `50.2%` have `transaction_date < account.open_date`. |

## Why `transactions.csv` Is Split into 4 Parts

Uncompressed `transactions.csv` is ~77.8 MB, which exceeds GitHub's 50 MB recommended file-size threshold. Splitting it into `transactions_part1.csv` (249,999 rows), `transactions_part2.csv` (250,000 rows), `transactions_part3.csv` (250,000 rows), and `transactions_part4.csv` (250,001 rows) keeps every file in the repository under 20 MB while preserving all `1,000,000` rows cleanly.

### Loading All 4 Transaction Parts in Python

```python
import glob
import pandas as pd

transactions = pd.concat(
    (pd.read_csv(p, encoding="utf-8-sig") for p in sorted(glob.glob("01_data/transactions_part*.csv"))),
    ignore_index=True,
)
transactions["transaction_date"] = pd.to_datetime(
    transactions["transaction_date"], dayfirst=True, format="mixed"
)
```

### Recombining into a Single `transactions.csv` (Optional)

In PowerShell (from inside `01_data/`):

```powershell
Get-Content transactions_part1.csv | Set-Content transactions.csv
foreach ($i in 2..4) {
    Get-Content "transactions_part$i.csv" | Select-Object -Skip 1 | Add-Content transactions.csv
}
```
