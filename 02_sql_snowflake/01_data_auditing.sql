CREATE DATABASE IF NOT EXISTS PRP_Project2;
USE DATABASE PRP_Project2;
USE SCHEMA PUBLIC;


-- ==========================
-- Row Counts of each tables
-- ==========================
SELECT 'transactions' AS table_name, COUNT(*) AS count_rows FROM transactions
UNION ALL
SELECT 'customers', COUNT(*) FROM customers
UNION ALL
SELECT 'accounts', COUNT(*) FROM accounts
UNION ALL
SELECT 'loans', COUNT(*) FROM loans
UNION ALL
SELECT 'branches', COUNT(*) FROM branches
UNION ALL
SELECT 'cards', COUNT(*) FROM cards
UNION ALL
SELECT 'merchants', COUNT(*) FROM merchants;


--==========================
-- Data Types of each Table
--==========================

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN
    ('TRANSACTIONS', 'ACCOUNTS', 'CUSTOMERS', 'LOANS',
    'BRANCHES', 'CARDS', 'MERCHANTS')
ORDER BY TABLE_NAME;


--=========================
-- Table 1: Accounts Table
--=========================
-- 1.1 Null values check

SELECT
    SUM(CASE WHEN ACCOUNT_ID IS NULL THEN 1 ELSE 0 END) AS null_account_id,
    SUM(CASE WHEN CUSTOMER_ID IS NULL THEN 1 ELSE 0 END) AS null_customer_id,
    SUM(CASE WHEN ACCOUNT_TYPE IS NULL THEN 1 ELSE 0 END) AS null_account_type,
    SUM(CASE WHEN BALANCE_USD IS NULL THEN 1 ELSE 0 END) AS null_balance_usd,
    SUM(CASE WHEN OPEN_DATE IS NULL THEN 1 ELSE 0 END) AS null_open_date,
    SUM(CASE WHEN BRANCH_ID IS NULL THEN 1 ELSE 0 END) AS null_branch_id
FROM ACCOUNTS;
-- Finding: 0 NULLs were found


-- 1.2 Primary Key Duplicacy Check

SELECT
    ACCOUNT_ID,
    COUNT(*) AS row_counts
FROM ACCOUNTS
GROUP BY ACCOUNT_ID
HAVING COUNT(*) > 1
ORDER BY row_counts;
-- Finding: 0 Primary Key Duplicacy were found


-- 1.3 Checking the Duplicacy of whole row

SELECT
    ACCOUNT_ID,
    CUSTOMER_ID,
    ACCOUNT_TYPE,
    BALANCE_USD,
    OPEN_DATE,
    BRANCH_ID,
    COUNT(*) AS ROW_COUNTS
FROM ACCOUNTS
GROUP BY ACCOUNT_ID, CUSTOMER_ID, ACCOUNT_TYPE, BALANCE_USD, OPEN_DATE, BRANCH_ID
HAVING COUNT(*) > 1;
-- Finding: There are also 0 rows which are duplicate


-- 1.4 Checking the Duplicacy of whole row except Primary Key

SELECT
    CUSTOMER_ID,
    ACCOUNT_TYPE,
    BALANCE_USD,
    OPEN_DATE,
    BRANCH_ID,
    COUNT(*) AS ROW_COUNTS
FROM ACCOUNTS
GROUP BY CUSTOMER_ID, ACCOUNT_TYPE, BALANCE_USD, OPEN_DATE, BRANCH_ID
HAVING COUNT(*) > 1;
-- Finding: There are also 0 rows which are duplicate


-- 1.5 Orphaned Foreign Key Check (Customer_ID)

SELECT
    a.ACCOUNT_ID,
    a.CUSTOMER_ID
FROM ACCOUNTS a
LEFT JOIN CUSTOMERS c
ON a.customer_id = c.customer_id
WHERE c.customer_id IS NULL;
-- Finding: 0 orphaned customer_id keys were found


-- 1.6 Orphaned Foreign Key Check (Branch_ID)

SELECT
    a.ACCOUNT_ID,
    a.BRANCH_ID
FROM ACCOUNTS a
LEFT JOIN BRANCHES b
ON a.branch_id = b.branch_id
WHERE b.branch_id IS NULL;
-- Finding: 0 orphaned branch_id keys were found


-- 1.7 Negative values in Balance_usd Column

SELECT
    ACCOUNT_ID,
    BALANCE_USD,
    OPEN_DATE
FROM ACCOUNTS
WHERE BALANCE_USD <= 0;
-- Finding: 0 rows were found with NEGATIVE Balance


-- 1.8 Checking the Date Range

SELECT
    MIN(OPEN_DATE) Earliest_Date,
    MAX(OPEN_DATE) Latest_Date,
    DATEDIFF(DAY, MIN(OPEN_DATE), MAX(OPEN_DATE)) Range_of_Date
FROM ACCOUNTS;
/* FINDING: 2019-01-01 -> 2025-12-31 (exactly 7 years of
   data). No future-dated rows. Dates are plausible. */


-- 1.9 Account_Type Category Check (should only be Checking / Savings / Business)

SELECT
    ACCOUNT_TYPE,
    COUNT(*) row_counts
FROM ACCOUNTS
GROUP BY ACCOUNT_TYPE
ORDER BY row_counts DESC;
-- Finding: Business: 24948, Savings: 24962, Checking: 25090

--=========================
-- Table 2: Customers Table
--=========================
-- 2.1 Null values check

SELECT
    SUM(CASE WHEN CUSTOMER_ID IS NULL THEN 1 ELSE 0 END) AS null_customer_id,
    SUM(CASE WHEN FIRST_NAME IS NULL THEN 1 ELSE 0 END) AS null_first_name,
    SUM(CASE WHEN LAST_NAME IS NULL THEN 1 ELSE 0 END) AS null_last_name,
    SUM(CASE WHEN EMAIL IS NULL THEN 1 ELSE 0 END) AS null_email,
    SUM(CASE WHEN CITY IS NULL THEN 1 ELSE 0 END) AS null_city,
    SUM(CASE WHEN CREDIT_SCORE IS NULL THEN 1 ELSE 0 END) AS null_credit_score,
    SUM(CASE WHEN CREATED_AT IS NULL THEN 1 ELSE 0 END) AS null_created_at
FROM CUSTOMERS;
-- Finding: 0 NULLs were found


-- 2.2 Primary Key Duplicacy Check

SELECT
    CUSTOMER_ID,
    COUNT(*) AS row_counts
FROM CUSTOMERS
GROUP BY CUSTOMER_ID
HAVING COUNT(*) > 1
ORDER BY row_counts;
-- Finding: 0 Primary Key Duplicacy were found


-- 2.3 Checking the Duplicacy of whole row

SELECT
    CUSTOMER_ID,
    FIRST_NAME,
    LAST_NAME,
    EMAIL,
    CITY,
    CREDIT_SCORE,
    CREATED_AT,
    COUNT(*) AS ROW_COUNTS
FROM CUSTOMERS
GROUP BY CUSTOMER_ID, FIRST_NAME, LAST_NAME, EMAIL, CITY, CREDIT_SCORE, CREATED_AT
HAVING COUNT(*) > 1;
-- Finding: There are also 0 rows which are duplicate


-- 2.4 Checking the Duplicacy of whole row except Primary Key

SELECT
    FIRST_NAME,
    LAST_NAME,
    EMAIL,
    CITY,
    CREDIT_SCORE,
    CREATED_AT,
    COUNT(*) AS ROW_COUNTS
FROM CUSTOMERS
GROUP BY FIRST_NAME, LAST_NAME, EMAIL, CITY, CREDIT_SCORE, CREATED_AT
HAVING COUNT(*) > 1;
-- Finding: There are also 0 rows which are duplicate


-- 2.5 Checking the Range of the credit score, it should be 300 to 850

SELECT
    MIN(CREDIT_SCORE) minimum_credit_score,
    MAX(CREDIT_SCORE) maximum_credit_score
FROM CUSTOMERS;
-- Finding: The credit Score lies inside the acceptable range, No Anomalies here.


-- 2.6 Checking the Date Range

SELECT
    MIN(CREATED_AT) Earliest_Date,
    MAX(CREATED_AT) Latest_Date,
    DATEDIFF(DAY, MIN(CREATED_AT), MAX(CREATED_AT)) Range_of_Date
FROM CUSTOMERS;
/* FINDING: 2019-01-01 -> 2025-12-31 (exactly 7 years of
   data). No future-dated rows, ANd they are in Concensus with the Account Opening Date.
   eg: The First Customer_ID Creation Date Cannot be before the First Account Opening Date.
   Dates are plausible. */



-- 2.7 Duplicate Email Check (same email reused across different customer_id)

SELECT
    EMAIL,
    COUNT(*) AS row_counts
FROM CUSTOMERS
GROUP BY EMAIL
HAVING row_counts > 1
ORDER BY row_counts DESC;
-- Finding: 3,373 emails reused across 7,600 customer rows


-- 2.8 City Concentration Check

SELECT
    COUNT(DISTINCT CITY) AS distinct_cities,
    COUNT(*) AS total_customers,
    ROUND(100.0 * COUNT(DISTINCT CITY) / COUNT(*), 1) AS pct_unique_cities
FROM CUSTOMERS;
-- Finding: 25,169 distinct cities / 50,000 customers (~50% unique)
-- -- flagged in the deck as an "unrealistic geographic distribution" limitation,
-- since real customer bases cluster into far fewer cities than this.


--=========================
-- Table 3: Cards Table
--=========================
-- 3.1 Null values check

SELECT
    SUM(CASE WHEN CARD_ID IS NULL THEN 1 ELSE 0 END) AS null_card_id,
    SUM(CASE WHEN ACCOUNT_ID IS NULL THEN 1 ELSE 0 END) AS null_account_id,
    SUM(CASE WHEN CARD_TYPE IS NULL THEN 1 ELSE 0 END) AS null_card_type,
    SUM(CASE WHEN EXPIRATION_DATE IS NULL THEN 1 ELSE 0 END) AS null_expiration_date
FROM CARDS;
-- Finding: 0 NULLs were found


-- 3.2 Primary Key Duplicacy Check

SELECT
    CARD_ID,
    COUNT(*) AS row_counts
FROM CARDS
GROUP BY CARD_ID
HAVING COUNT(*) > 1
ORDER BY row_counts;
-- Finding: 0 Primary Key Duplicacy were found


-- 3.3 Checking the Duplicacy of whole row

SELECT
    CARD_ID,
    ACCOUNT_ID,
    CARD_TYPE,
    EXPIRATION_DATE,
    COUNT(*) AS ROW_COUNTS
FROM CARDS
GROUP BY CARD_ID, ACCOUNT_ID, CARD_TYPE, EXPIRATION_DATE
HAVING COUNT(*) > 1;
-- Finding: There are also 0 rows which are duplicate


-- 3.4 Checking the Duplicacy of whole row except Primary Key

SELECT
    ACCOUNT_ID,
    CARD_TYPE,
    EXPIRATION_DATE,
    COUNT(*) AS ROW_COUNTS
FROM CARDS
GROUP BY ACCOUNT_ID, CARD_TYPE, EXPIRATION_DATE
HAVING COUNT(*) > 1;
-- Finding: 10 Duplicate Rows were found. an account
-- with two Debit cards sharing the same expiration date is realistic, not a
-- data-quality bug) — treat hits here as informational, not an error.


-- 3.5 Orphaned Foreign Key Check (Account_ID)

SELECT
    *
FROM CARDS c
LEFT JOIN ACCOUNTS a
ON c.account_id = a.account_id
WHERE a.account_id IS NULL;
-- Finding: 0 Orphan foreign keys were found


-- 3.6 Card_Type Category Check (should only be Debit / Credit)

SELECT
    CARD_TYPE,
    COUNT(*) AS row_counts
FROM CARDS
GROUP BY CARD_TYPE
ORDER BY row_counts DESC;
-- Finding: exactly 2 distinct values -> Debit, Credit.


-- 3.7 Checking the Expiration Date Range

SELECT
    MIN(EXPIRATION_DATE) Earliest_Expiry,
    MAX(EXPIRATION_DATE) Latest_Expiry,
    DATEDIFF(DAY, MIN(EXPIRATION_DATE), MAX(EXPIRATION_DATE)) Range_of_Date
FROM CARDS;
-- Finding: 2025-01-01 -> 2032-12-31


-- 3.8 Already-Expired Cards (informational — not a data error, just a real-world
-- business-logic note relevant to any dashboard showing "active" card counts)

SELECT
    COUNT(*) AS already_expired_cards
FROM CARDS
WHERE EXPIRATION_DATE < CURRENT_DATE();
-- Finding: ~21.5%-24.1% of cards already expired (shifts daily with CURRENT_DATE())
-- NOTE: no card-status field exists in the data (see Assumptions slide), so
-- any card-portfolio KPI needs to explicitly decide whether to exclude these.



--=========================
-- Table 4: Loans Table
--=========================
-- 4.1 Null values check

SELECT
    SUM(CASE WHEN LOAN_ID IS NULL THEN 1 ELSE 0 END) AS null_loan_id,
    SUM(CASE WHEN CUSTOMER_ID IS NULL THEN 1 ELSE 0 END) AS null_customer_id,
    SUM(CASE WHEN LOAN_AMOUNT IS NULL THEN 1 ELSE 0 END) AS null_loan_amount,
    SUM(CASE WHEN INTEREST_RATE IS NULL THEN 1 ELSE 0 END) AS null_interest_rate,
    SUM(CASE WHEN START_DATE IS NULL THEN 1 ELSE 0 END) AS null_start_date
FROM LOANS;
-- Finding: 0 NULLs were Found


-- 4.2 Primary Key Duplicacy Check

SELECT
    LOAN_ID,
    COUNT(*) AS row_counts
FROM LOANS
GROUP BY LOAN_ID
HAVING COUNT(*) > 1
ORDER BY row_counts;
-- Finding: 0 Duplicate Primary Rows were Found


-- 4.3 Checking the Duplicacy of whole row

SELECT
    LOAN_ID,
    CUSTOMER_ID,
    LOAN_AMOUNT,
    INTEREST_RATE,
    START_DATE,
    COUNT(*) AS ROW_COUNTS
FROM LOANS
GROUP BY LOAN_ID, CUSTOMER_ID, LOAN_AMOUNT, INTEREST_RATE, START_DATE
HAVING COUNT(*) > 1;
-- Finding: 0 Duplicate Rows were Found


-- 4.4 Checking the Duplicacy of whole row except Primary Key

SELECT
    CUSTOMER_ID,
    LOAN_AMOUNT,
    INTEREST_RATE,
    START_DATE,
    COUNT(*) AS ROW_COUNTS
FROM LOANS
GROUP BY CUSTOMER_ID, LOAN_AMOUNT, INTEREST_RATE, START_DATE
HAVING COUNT(*) > 1;
-- Finding: 0 Rows were found
-- NOTE: informational if hits appear — a customer taking two loans of the exact
-- same amount/rate/date is unlikely but not logically impossible.


-- Customers With Multiple Loans
SELECT
    CUSTOMER_ID,
    COUNT(*) AS Total_Loans,
    SUM(LOAN_AMOUNT) AS Total_Loan_Amount
FROM LOANS
GROUP BY CUSTOMER_ID
HAVING Total_loans > 1
ORDER BY Total_Loan_Amount DESC, Total_Loans DESC;
-- Finding: There are 6038 Unique customers who has taken Multiple Loans


-- 4.5 Orphaned Foreign Key Check (Customer_ID)

SELECT
    l.LOAN_ID,
    l.CUSTOMER_ID
FROM LOANS l
LEFT JOIN CUSTOMERS c
ON l.customer_id = c.customer_id
WHERE c.customer_id IS NULL;
-- Finding: 0 Orphan foreign keys were found


-- 4.6 Negative or Zero values in Loan_Amount Column

SELECT
    LOAN_ID,
    LOAN_AMOUNT,
    START_DATE
FROM LOANS
WHERE LOAN_AMOUNT <= 0;
-- Finding: NO Negative Loan Amounts were found.


-- 4.7 Checking the Interest Rate Range

SELECT
    MIN(INTEREST_RATE) minimum_interest_rate,
    MAX(INTEREST_RATE) maximum_interest_rate
FROM LOANS;
-- Finding: 2.0 -> 15.0


-- 4.8 Checking the Date Range

SELECT
    MIN(START_DATE) Earliest_Date,
    MAX(START_DATE) Latest_Date,
    DATEDIFF(DAY, MIN(START_DATE), MAX(START_DATE)) Range_of_Date
FROM LOANS;
-- Finding: 2019-01-01 -> 2025-12-31



--=========================
-- Table 5: Merchants Table
--=========================
-- 5.1 Null values check

SELECT
    SUM(CASE WHEN MERCHANT_ID IS NULL THEN 1 ELSE 0 END) AS null_merchant_id,
    SUM(CASE WHEN MERCHANT_NAME IS NULL THEN 1 ELSE 0 END) AS null_merchant_name,
    SUM(CASE WHEN CITY IS NULL THEN 1 ELSE 0 END) AS null_city
FROM MERCHANTS;
-- Finding: 0 NULLs were Found


-- 5.2 Primary Key Duplicacy Check

SELECT
    MERCHANT_ID,
    COUNT(*) AS row_counts
FROM MERCHANTS
GROUP BY MERCHANT_ID
HAVING COUNT(*) > 1
ORDER BY row_counts;
-- Finding: 0 Duplicate Primary Keys were Found


-- 5.3 Checking the Duplicacy of whole row

SELECT
    MERCHANT_ID,
    MERCHANT_NAME,
    CITY,
    COUNT(*) AS ROW_COUNTS
FROM MERCHANTS
GROUP BY MERCHANT_ID, MERCHANT_NAME, CITY
HAVING COUNT(*) > 1;
-- Finding: 0 Duplicate Rows were Found


-- 5.4 Checking the Duplicacy of whole row except Primary Key
-- (i.e. same merchant name + city reused under a different merchant_id)

SELECT
    MERCHANT_NAME,
    CITY,
    COUNT(*) AS ROW_COUNTS
FROM MERCHANTS
GROUP BY MERCHANT_NAME, CITY
HAVING COUNT(*) > 1;
-- Finding: 0 Duplicate Merchants were Found under different merchant_id
-- NOTE: informational if hits appear — two different merchant_ids sharing a
-- name+city could be a legitimate chain (two branches of the same brand).


-- 5.5 Merchant City Concentration Check

SELECT
    COUNT(DISTINCT CITY) AS distinct_cities,
    COUNT(*) AS total_merchants,
    ROUND(100.0 * COUNT(DISTINCT CITY) / COUNT(*), 1) AS pct_unique_cities
FROM MERCHANTS;
-- Finding: 86.3% unique merchant cities (4,313 distinct / 5,000 merchants)


--=========================
-- Table 6: Branches Table
--=========================
-- 6.1 Null values check

SELECT
    SUM(CASE WHEN BRANCH_ID IS NULL THEN 1 ELSE 0 END) AS null_branch_id,
    SUM(CASE WHEN BRANCH_NAME IS NULL THEN 1 ELSE 0 END) AS null_branch_name,
    SUM(CASE WHEN MANAGER_NAME IS NULL THEN 1 ELSE 0 END) AS null_manager_name,
    SUM(CASE WHEN CITY IS NULL THEN 1 ELSE 0 END) AS null_city,
    SUM(CASE WHEN COUNTRY IS NULL THEN 1 ELSE 0 END) AS null_country
FROM BRANCHES;
-- Finding: 0 NULLs were Found


-- 6.2 Primary Key Duplicacy Check

SELECT
    BRANCH_ID,
    COUNT(*) AS row_counts
FROM BRANCHES
GROUP BY BRANCH_ID
HAVING COUNT(*) > 1
ORDER BY row_counts;
-- Finding: NO Duplicate Primary Key were Found


-- 6.3 Checking the Duplicacy of whole row

SELECT
    BRANCH_ID,
    BRANCH_NAME,
    MANAGER_NAME,
    CITY,
    COUNTRY,
    COUNT(*) AS ROW_COUNTS
FROM BRANCHES
GROUP BY BRANCH_ID, BRANCH_NAME, MANAGER_NAME, CITY, COUNTRY
HAVING COUNT(*) > 1;
-- Finding: NO Duplicate Rows were Found


-- 6.4 Checking the Duplicacy of whole row except Primary Key

SELECT
    BRANCH_NAME,
    MANAGER_NAME,
    CITY,
    COUNTRY,
    COUNT(*) AS ROW_COUNTS
FROM BRANCHES
GROUP BY BRANCH_NAME, MANAGER_NAME, CITY, COUNTRY
HAVING COUNT(*) > 1;
-- Finding: NO Duplicate Rows were Found


-- 6.5 Country Value Check (is it really 100% one value, e.g. "USA"?)

SELECT
    COUNTRY,
    COUNT(*) AS branch_count
FROM BRANCHES
GROUP BY COUNTRY
ORDER BY branch_count DESC;
-- Finding: All the Branches are from same Country i.e 'USA'


-- 6.6 Branch Manager Name Duplicate Check
-- (same manager listed at more than one branch — informational, not necessarily
-- an error, but worth knowing before using manager_name as a stakeholder label)

SELECT
    MANAGER_NAME,
    COUNT(*) AS branch_count
FROM BRANCHES
GROUP BY MANAGER_NAME
HAVING COUNT(*) > 1
ORDER BY branch_count DESC;
-- Finding: 0 duplicate branch managers


-- 6.7 Branch Name Duplicate Check
SELECT
    BRANCH_NAME,
    COUNT(*) AS branch_count
FROM BRANCHES
GROUP BY BRANCH_NAME
HAVING COUNT(*) > 1
ORDER BY branch_count DESC;
-- Finding: 5 branch names are duplicated across 11 branch_ids (494 unique names / 500 branches);
-- downstream branch visuals and slicers should key by BRANCH_ID rather than BRANCH_NAME.




--=========================
-- Table 7: Transactions Table
--=========================
-- 7.1 Null values check

SELECT
    SUM(CASE WHEN TRANSACTION_ID IS NULL THEN 1 ELSE 0 END) AS null_transaction_id,
    SUM(CASE WHEN ACCOUNT_ID IS NULL THEN 1 ELSE 0 END) AS null_account_id,
    SUM(CASE WHEN MERCHANT_ID IS NULL THEN 1 ELSE 0 END) AS null_merchant_id,
    SUM(CASE WHEN AMOUNT_USD IS NULL THEN 1 ELSE 0 END) AS null_amount_usd,
    SUM(CASE WHEN TRANSACTION_DATE IS NULL THEN 1 ELSE 0 END) AS null_transaction_date
FROM TRANSACTIONS;
-- Finding: 0 NULLs were Found


-- 7.2 Primary Key Duplicacy Check

SELECT
    TRANSACTION_ID,
    COUNT(*) AS row_counts
FROM TRANSACTIONS
GROUP BY TRANSACTION_ID
HAVING COUNT(*) > 1
ORDER BY row_counts;
-- Finding: NO Duplicate Primary Key were found


-- 7.3 Checking the Duplicacy of whole row

SELECT
    TRANSACTION_ID,
    ACCOUNT_ID,
    MERCHANT_ID,
    AMOUNT_USD,
    TRANSACTION_DATE,
    COUNT(*) AS ROW_COUNTS
FROM TRANSACTIONS
GROUP BY TRANSACTION_ID, ACCOUNT_ID, MERCHANT_ID, AMOUNT_USD, TRANSACTION_DATE
HAVING COUNT(*) > 1;
-- Finding: NO Duplicate Rows were Found


-- 7.4 Checking the Duplicacy of whole row except Primary Key
-- (a real fraud-relevant pattern to check regardless of expected result: the
-- exact same account/merchant/amount/timestamp appearing twice would be a
-- legitimate duplicate-charge anomaly, not just a data-quality artifact)

SELECT
    ACCOUNT_ID,
    MERCHANT_ID,
    AMOUNT_USD,
    TRANSACTION_DATE,
    COUNT(*) AS ROW_COUNTS
FROM TRANSACTIONS
GROUP BY ACCOUNT_ID, MERCHANT_ID, AMOUNT_USD, TRANSACTION_DATE
HAVING COUNT(*) > 1;
-- Finding: NO Duplicate Rows were Found


-- 7.5 Orphaned Foreign Key Check (Account_ID)

SELECT
    t.TRANSACTION_ID,
    t.ACCOUNT_ID
FROM TRANSACTIONS t
LEFT JOIN ACCOUNTS a
ON t.account_id = a.account_id
WHERE a.account_id IS NULL;
-- Finding: NO Orphan Foreign Keys were Found


-- 7.6 Orphaned Foreign Key Check (Merchant_ID)

SELECT
    t.TRANSACTION_ID,
    t.MERCHANT_ID
FROM TRANSACTIONS t
LEFT JOIN MERCHANTS m
ON t.merchant_id = m.merchant_id
WHERE m.merchant_id IS NULL;
-- Finding: NO Orphan Foreign Keys were Found


-- 7.7 Negative or Zero values in Amount_USD Column

SELECT
    TRANSACTION_ID,
    AMOUNT_USD,
    TRANSACTION_DATE
FROM TRANSACTIONS
WHERE AMOUNT_USD <= 0;
-- Finding: NO Negative or Zero values were Found in Amount_USD Column


-- 7.8 Checking the Date Range

SELECT
    MIN(TRANSACTION_DATE) Earliest_Date,
    MAX(TRANSACTION_DATE) Latest_Date,
    DATEDIFF(DAY, MIN(TRANSACTION_DATE), MAX(TRANSACTION_DATE)) Range_of_Date
FROM TRANSACTIONS;
-- Finding: 2019-01-01 00:00:23 -> 2025-12-31 23:55:27


-- 7.9 Extreme Outlier Check on Amount_USD (top percentiles — informational,
-- relevant context before setting fraud-score thresholds in the diagnostic
-- analysis phase, not itself a data-quality error)

SELECT
    MIN(AMOUNT_USD) AS min_amount,
    APPROX_PERCENTILE(AMOUNT_USD, 0.50) AS median_amount,
    APPROX_PERCENTILE(AMOUNT_USD, 0.95) AS p95_amount,
    APPROX_PERCENTILE(AMOUNT_USD, 0.99) AS p99_amount,
    MAX(AMOUNT_USD) AS max_amount
FROM TRANSACTIONS;
-- Finding: minimum amount: 1.02, median amount: 4999.7807105801,
-- 95th percentile: 9504.1952162979, 99th percentile: 9901.5133446077, max amount: 9999.98



--===========================================
-- Section 8: Cross-Table Consistency Checks
-- (checks that need two tables joined at once — kept separate from the
-- single-table sections above since they don't belong to just one table)
--===========================================

-- 8.1 Timeline Logic: Accounts opened BEFORE their owning customer existed
-- (impossible in a real bank — the single biggest data-quality finding in
-- the whole project; feeds the date_logic_flag built in the cleaning step)

SELECT
    a.ACCOUNT_ID,
    a.OPEN_DATE,
    c.CUSTOMER_ID,
    c.CREATED_AT
FROM ACCOUNTS a
JOIN CUSTOMERS c
ON a.customer_id = c.customer_id
WHERE a.OPEN_DATE < c.CREATED_AT;
-- Finding: 37,408 / 75,000 accounts affected (49.9%)

SELECT
    COUNT(*) AS bad_accounts,
    (SELECT COUNT(*) FROM ACCOUNTS) AS total_accounts,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM ACCOUNTS), 1) AS pct_affected
FROM ACCOUNTS a
JOIN CUSTOMERS c ON a.customer_id = c.customer_id
WHERE a.OPEN_DATE < c.CREATED_AT;
-- Finding: 49.9% of accounts are affected with this anomaly


-- 8.2 Timeline Logic: Loans started BEFORE the borrowing customer existed

SELECT
    COUNT(*) AS bad_loans,
    (SELECT COUNT(*) FROM LOANS) AS total_loans,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM LOANS), 1) AS pct_affected
FROM LOANS l
JOIN CUSTOMERS c
ON l.customer_id = c.customer_id
WHERE l.START_DATE < c.CREATED_AT;
-- Finding: 15,069 / 30,000 loans affected (50.2%)



-- 8.3 Timeline Logic: Transactions dated BEFORE their account was opened

SELECT
    COUNT(*) AS bad_transactions,
    (SELECT COUNT(*) FROM TRANSACTIONS) AS total_transactions,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM TRANSACTIONS), 1) AS pct_affected
FROM TRANSACTIONS t
JOIN ACCOUNTS a ON t.account_id = a.account_id
WHERE t.TRANSACTION_DATE < a.OPEN_DATE;
-- Finding: 501,669 / 1,000,000 transactions affected (50.2%)


-- 8.4 Branch Size Distribution (accounts per branch) — confirms the engineered
-- branch_id assignment produced realistic variance, not an obviously flat split

SELECT
    MIN(account_count) AS smallest_branch,
    MAX(account_count) AS largest_branch,
    ROUND(AVG(account_count), 1) AS avg_accounts_per_branch,
    MEDIAN(account_count) AS median_accounts_per_branch
FROM (
    SELECT BRANCH_ID, COUNT(*) AS account_count
    FROM ACCOUNTS
    GROUP BY BRANCH_ID
);
-- Finding: 18 to 1,314 accounts/branch, mean ~150


-- 8.5 Cross-check: does every branch actually get used, or are any of the
-- 500 branches sitting completely empty (0 accounts)?

SELECT
    COUNT(*) AS branches_with_zero_accounts
FROM BRANCHES b
LEFT JOIN ACCOUNTS a ON b.branch_id = a.branch_id
WHERE a.branch_id IS NULL;
-- Finding: 0 branches with zero accounts
