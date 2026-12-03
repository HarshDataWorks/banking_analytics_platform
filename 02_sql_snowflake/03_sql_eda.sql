USE DATABASE PRP_Project2;
USE SCHEMA PUBLIC;

/* ============================================================================
   03 — SQL EXPLORATORY DATA ANALYSIS (Snowflake)
   Areas: Customer Base, Account Portfolio, Card Portfolio, Loan Book,
          Transactions, Branch Network.
============================================================================ */


-- ============================================================================
-- AREA 1: CUSTOMER BASE
-- ============================================================================

-- 1.1 Credit score distribution by band (Poor/Fair/Good/Very Good/Exceptional)
SELECT
    CASE
        WHEN credit_score BETWEEN 300 AND 579 THEN '1. Poor (300-579)'
        WHEN credit_score BETWEEN 580 AND 669 THEN '2. Fair (580-669)'
        WHEN credit_score BETWEEN 670 AND 739 THEN '3. Good (670-739)'
        WHEN credit_score BETWEEN 740 AND 799 THEN '4. Very Good (740-799)'
        WHEN credit_score BETWEEN 800 AND 850 THEN '5. Exceptional (800-850)'
    END AS credit_score_band,
    COUNT(*) AS customer_count,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM CUSTOMERS), 1) AS pct_of_customers
FROM CUSTOMERS
GROUP BY credit_score_band
ORDER BY credit_score_band;


-- 1.2 Tenure cohorts from created_at (0-1yr, 1-3yr, 3-5yr, 5yr+)
SELECT
    CASE
        WHEN (DATEDIFF(DAY, created_at, CURRENT_DATE()) / 365.25) < 1 THEN '1. 0-1yr'
        WHEN (DATEDIFF(DAY, created_at, CURRENT_DATE()) / 365.25) < 3 THEN '2. 1-3yr'
        WHEN (DATEDIFF(DAY, created_at, CURRENT_DATE()) / 365.25) < 5 THEN '3. 3-5yr'
        ELSE '4. 5yr+'
    END AS tenure_cohort,
    COUNT(*) AS customer_count,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM CUSTOMERS), 1) AS pct_of_customers
FROM CUSTOMERS
GROUP BY tenure_cohort
ORDER BY tenure_cohort;


-- 1.3 Customer count by city (top 20)
-- NOTE: cities are ~50.3% unique per customer (25,169 distinct / 50,000),
-- so this query demonstrates technique rather than real concentration.
SELECT
    city,
    COUNT(*) AS customer_count
FROM CUSTOMERS
GROUP BY city
ORDER BY customer_count DESC
LIMIT 20;


-- 1.4 Products per customer: accounts, cards, loans (distribution)
WITH product_count AS (
    SELECT
        c.customer_id,
        COUNT(DISTINCT a.account_id) AS account_count,
        COUNT(DISTINCT cd.card_id) AS card_count,
        COUNT(DISTINCT l.loan_id) AS loan_count
    FROM CUSTOMERS c
    LEFT JOIN ACCOUNTS a ON c.customer_id = a.customer_id
    LEFT JOIN CARDS cd ON cd.account_id = a.account_id
    LEFT JOIN LOANS l ON l.customer_id = c.customer_id
    GROUP BY c.customer_id
)
SELECT
    account_count,
    card_count,
    loan_count,
    COUNT(*) AS customer_with_this_combo
FROM product_count
GROUP BY account_count, card_count, loan_count
ORDER BY customer_with_this_combo DESC
LIMIT 20;


-- ============================================================================
-- AREA 2: ACCOUNT PORTFOLIO
-- ============================================================================

-- 2.1 Balance distribution by account_type — mean, P10, median, P90
SELECT
    ACCOUNT_TYPE,
    COUNT(*) AS account_count,
    ROUND(AVG(BALANCE_USD), 2) AS mean_balance,
    APPROX_PERCENTILE(BALANCE_USD, 0.10) AS p10_balance,
    APPROX_PERCENTILE(BALANCE_USD, 0.50) AS median_balance,
    APPROX_PERCENTILE(BALANCE_USD, 0.90) AS p90_balance
FROM ACCOUNTS
GROUP BY ACCOUNT_TYPE
ORDER BY mean_balance;

-- Clean-timeline variant (excludes date_logic_flag = TRUE rows) for comparison:
SELECT
    account_type,
    COUNT(*) AS account_count,
    ROUND(AVG(balance_usd), 2) AS mean_balance
FROM ACCOUNTS
WHERE date_logic_flag = FALSE
GROUP BY account_type;


-- 2.2 Balance trend by open_date cohort (monthly)
SELECT
    DATE_TRUNC('MONTH', OPEN_DATE) AS open_month,
    COUNT(*) AS accounts_opened,
    ROUND(AVG(BALANCE_USD), 2) AS avg_balance,
    SUM(BALANCE_USD) AS total_balance
FROM ACCOUNTS
GROUP BY open_month
ORDER BY open_month;


-- 2.3 Total AUM & account count per branch, ranked (Pareto view)
SELECT
    a.branch_id,
    b.branch_name,
    COUNT(*) AS account_count,
    ROUND(SUM(a.balance_usd), 2) AS total_aum,
    ROUND(100.0 * SUM(a.balance_usd) / (SELECT SUM(BALANCE_USD) FROM ACCOUNTS), 2) AS pct_of_total_aum,
    ROUND(
        100.0 * SUM(SUM(a.balance_usd)) OVER (ORDER BY SUM(a.balance_usd) DESC)
        / SUM(SUM(a.balance_usd)) OVER (),
        2
    ) AS cumulative_pct_aum
FROM ACCOUNTS a
JOIN BRANCHES b ON a.branch_id = b.branch_id
GROUP BY a.branch_id, b.branch_name
ORDER BY total_aum DESC;


-- ============================================================================
-- AREA 3: CARD PORTFOLIO
-- ============================================================================

-- 3.1 Debit vs credit split, by account_type and overall
SELECT
    a.account_type,
    cd.card_type,
    COUNT(*) AS card_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY a.account_type), 2) AS pct_within_account_type
FROM CARDS cd
JOIN ACCOUNTS a ON cd.account_id = a.account_id
GROUP BY a.account_type, cd.card_type
ORDER BY a.account_type, cd.card_type;

SELECT
    card_type,
    COUNT(*) AS card_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_all_cards
FROM CARDS
GROUP BY card_type;


-- 3.2 Cards nearing expiration (30/60/90 days from today)
SELECT
    CASE
        WHEN EXPIRATION_DATE BETWEEN CURRENT_DATE() AND DATEADD(DAY, 30, CURRENT_DATE()) THEN '1. Within 30 Days'
        WHEN EXPIRATION_DATE BETWEEN CURRENT_DATE() AND DATEADD(DAY, 60, CURRENT_DATE()) THEN '2. Within 60 Days'
        WHEN EXPIRATION_DATE BETWEEN CURRENT_DATE() AND DATEADD(DAY, 90, CURRENT_DATE()) THEN '3. Within 90 Days'
        WHEN EXPIRATION_DATE < CURRENT_DATE() THEN '4. Already Expired'
        ELSE '5. More Than 90 Days Out'
    END AS expiry_window,
    COUNT(*) AS card_count
FROM CARDS
GROUP BY expiry_window
ORDER BY expiry_window;


-- ============================================================================
-- AREA 4: LOAN BOOK
-- ============================================================================

-- 4.1 Loan amount distribution — P25/P50/P75/P90/P99
SELECT
    APPROX_PERCENTILE(loan_amount, 0.25) AS p25,
    APPROX_PERCENTILE(loan_amount, 0.50) AS p50_median,
    APPROX_PERCENTILE(loan_amount, 0.75) AS p75,
    APPROX_PERCENTILE(loan_amount, 0.90) AS p90,
    APPROX_PERCENTILE(loan_amount, 0.99) AS p99,
    ROUND(AVG(loan_amount), 2) AS mean_loan_amount
FROM LOANS;


-- 4.2 Interest rate distribution & relationship to loan_amount
SELECT
    APPROX_PERCENTILE(interest_rate, 0.25) AS p25_rate,
    APPROX_PERCENTILE(interest_rate, 0.50) AS p50_rate,
    APPROX_PERCENTILE(interest_rate, 0.75) AS p75_rate,
    CORR(interest_rate, loan_amount) AS correlation_amount_vs_rate
FROM LOANS;


-- 4.3 Avg loan_amount & interest_rate within each credit_score band
SELECT
    CASE
        WHEN c.credit_score BETWEEN 300 AND 579 THEN '1. Poor (300-579)'
        WHEN c.credit_score BETWEEN 580 AND 669 THEN '2. Fair (580-669)'
        WHEN c.credit_score BETWEEN 670 AND 739 THEN '3. Good (670-739)'
        WHEN c.credit_score BETWEEN 740 AND 799 THEN '4. Very Good (740-799)'
        WHEN c.credit_score BETWEEN 800 AND 850 THEN '5. Exceptional (800-850)'
    END AS credit_score_band,
    COUNT(*) AS loan_count,
    ROUND(AVG(l.loan_amount), 2) AS avg_loan_amount,
    ROUND(AVG(l.interest_rate), 2) AS avg_interest_rate
FROM LOANS l
JOIN CUSTOMERS c ON l.customer_id = c.customer_id
GROUP BY credit_score_band
ORDER BY credit_score_band;


-- 4.4 Originations by month, quarter, and year
SELECT
    DATE_TRUNC('MONTH', START_DATE) AS origination_month,
    COUNT(*) AS loans_originated,
    SUM(LOAN_AMOUNT) AS total_originated_amount
FROM LOANS
GROUP BY origination_month
ORDER BY origination_month;

SELECT
    DATE_TRUNC('QUARTER', START_DATE) AS origination_quarter,
    COUNT(*) AS loans_originated,
    SUM(LOAN_AMOUNT) AS total_originated_amount
FROM LOANS
GROUP BY origination_quarter
ORDER BY origination_quarter;

SELECT
    YEAR(START_DATE) AS origination_year,
    COUNT(*) AS loans_originated,
    SUM(LOAN_AMOUNT) AS total_originated_amount
FROM LOANS
GROUP BY origination_year
ORDER BY origination_year;


-- ============================================================================
-- AREA 5: TRANSACTIONS
-- ============================================================================

-- 5.1 Daily, weekly, and monthly volume trends (count & sum)
SELECT
    DATE_TRUNC('DAY', transaction_date) AS txn_day,
    COUNT(*) AS txn_count,
    ROUND(SUM(amount_usd), 2) AS txn_total_usd
FROM TRANSACTIONS
GROUP BY txn_day
ORDER BY txn_day;

SELECT
    DATE_TRUNC('WEEK', transaction_date) AS txn_week,
    COUNT(*) AS txn_count,
    ROUND(SUM(amount_usd), 2) AS txn_total_usd
FROM TRANSACTIONS
GROUP BY txn_week
ORDER BY txn_week;

SELECT
    DATE_TRUNC('MONTH', transaction_date) AS txn_month,
    COUNT(*) AS txn_count,
    ROUND(SUM(amount_usd), 2) AS txn_total_usd
FROM TRANSACTIONS
GROUP BY txn_month
ORDER BY txn_month;


-- 5.2 Time-of-day & day-of-week activity heatmap
SELECT
    DAYNAME(TRANSACTION_DATE) AS day_of_week,
    HOUR(TRANSACTION_DATE) AS hour_of_day,
    COUNT(*) AS txn_count
FROM TRANSACTIONS
GROUP BY day_of_week, hour_of_day
ORDER BY
    DECODE(day_of_week, 'Mon', 1, 'Tue', 2, 'Wed', 3, 'Thu', 4, 'Fri', 5, 'Sat', 6, 'Sun', 7),
    hour_of_day;


-- 5.3 Transaction size distribution, incl. top 1% tail
SELECT
    APPROX_PERCENTILE(amount_usd, 0.50) AS median_amount,
    APPROX_PERCENTILE(amount_usd, 0.90) AS p90_amount,
    APPROX_PERCENTILE(amount_usd, 0.95) AS p95_amount,
    APPROX_PERCENTILE(amount_usd, 0.99) AS p99_amount,
    MAX(amount_usd) AS max_amount,
    ROUND(AVG(amount_usd), 2) AS mean_amount
FROM TRANSACTIONS;


-- 5.4 Top 20 merchants by volume & value, merchant concentration
SELECT
    m.merchant_id,
    m.merchant_name,
    COUNT(*) AS txn_count,
    SUM(t.AMOUNT_USD) AS total_value,
    ROUND(100.0 * SUM(t.AMOUNT_USD) / SUM(SUM(t.AMOUNT_USD)) OVER (), 3) AS pct_of_total_value
FROM TRANSACTIONS t
JOIN MERCHANTS m ON t.MERCHANT_ID = m.merchant_id
GROUP BY m.merchant_id, m.merchant_name
ORDER BY total_value DESC
LIMIT 20;


-- ============================================================================
-- AREA 6: BRANCH NETWORK
-- ============================================================================

-- 6.1 Branch size distribution (accounts per branch)
SELECT
    BRANCH_ID,
    COUNT(*) AS account_count
FROM ACCOUNTS
GROUP BY BRANCH_ID
ORDER BY account_count DESC;

SELECT
    MIN(account_count) AS smallest_branch,
    MAX(account_count) AS largest_branch,
    ROUND(AVG(account_count), 1) AS avg_accounts_per_branch,
    MEDIAN(account_count) AS median_accounts_per_branch
FROM (
    SELECT
        branch_id,
        COUNT(*) AS account_count
    FROM ACCOUNTS
    GROUP BY branch_id
);


-- 6.2 Branch-level deposit & loan concentration
-- Loans have no direct branch_id, so each customer's loans are attributed to
-- the branch of their PRIMARY account (highest balance_usd). Accounts and
-- loans are pre-aggregated in separate CTEs before joining to BRANCHES to
-- avoid a many-to-many Cartesian product within branches.
WITH customer_primary_branch AS (
    SELECT
        CUSTOMER_ID,
        BRANCH_ID
    FROM (
        SELECT
            CUSTOMER_ID,
            BRANCH_ID,
            ROW_NUMBER() OVER (PARTITION BY CUSTOMER_ID ORDER BY BALANCE_USD DESC, ACCOUNT_ID) AS rn
        FROM ACCOUNTS
    )
    WHERE rn = 1
),
branch_deposits AS (
    SELECT
        branch_id,
        COUNT(*) AS account_count,
        SUM(balance_usd) AS total_deposit
    FROM ACCOUNTS
    GROUP BY branch_id
),
branch_loans AS (
    SELECT
        cpb.branch_id,
        COUNT(l.loan_id) AS loan_count_attributed,
        SUM(l.loan_amount) AS total_loan_attributed
    FROM customer_primary_branch cpb
    JOIN LOANS l ON cpb.customer_id = l.customer_id
    GROUP BY cpb.branch_id
)
SELECT
    b.branch_id,
    b.branch_name,
    COALESCE(bd.account_count, 0) AS account_count,
    ROUND(COALESCE(bd.total_deposit, 0), 2) AS total_deposit,
    ROUND(COALESCE(bl.total_loan_attributed, 0), 2) AS total_loan_attributed,
    ROUND(100.0 * COALESCE(bl.total_loan_attributed, 0) / NULLIF(bd.total_deposit, 0), 1) AS pct_loan_of_total_deposit,
    COALESCE(bl.loan_count_attributed, 0) AS loan_count_attributed
FROM BRANCHES b
LEFT JOIN branch_deposits bd ON b.branch_id = bd.branch_id
LEFT JOIN branch_loans bl ON b.branch_id = bl.branch_id
ORDER BY total_deposit DESC;
