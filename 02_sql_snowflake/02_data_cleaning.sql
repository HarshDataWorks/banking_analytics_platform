USE DATABASE PRP_Project2;
USE SCHEMA PUBLIC;

/* ============================================================================
   02 — DATA CLEANING, CONSTRAINTS & DISCLOSURE FLAGS (Snowflake)
   Purpose:
     Unlike 01_data_auditing.sql (read-only), this script alters live tables:
       1. Adds RELY-based PK/FK constraints so Snowflake documents the schema
          and Power BI auto-detects table relationships on connect.
       2. Adds explicit disclosure flags (`date_logic_flag`,
          `city_country_synthetic_flag`) — FLAG, NEVER DELETE.
============================================================================ */


-- ============================================================================
-- PART 1 — Add PK / FK constraints
-- ============================================================================

ALTER TABLE CUSTOMERS
    ADD CONSTRAINT pk_customers PRIMARY KEY (customer_id);
ALTER TABLE ACCOUNTS
    ADD CONSTRAINT pk_accounts PRIMARY KEY (account_id);
ALTER TABLE BRANCHES
    ADD CONSTRAINT pk_branches PRIMARY KEY (branch_id);
ALTER TABLE MERCHANTS
    ADD CONSTRAINT pk_merchants PRIMARY KEY (merchant_id);
ALTER TABLE CARDS
    ADD CONSTRAINT pk_cards PRIMARY KEY (card_id);
ALTER TABLE LOANS
    ADD CONSTRAINT pk_loans PRIMARY KEY (loan_id);
ALTER TABLE TRANSACTIONS
    ADD CONSTRAINT pk_transactions PRIMARY KEY (transaction_id);

ALTER TABLE ACCOUNTS ADD CONSTRAINT fk_accounts_customer
    FOREIGN KEY (customer_id) REFERENCES CUSTOMERS(customer_id);
ALTER TABLE ACCOUNTS ADD CONSTRAINT fk_accounts_branch
    FOREIGN KEY (branch_id) REFERENCES BRANCHES(branch_id);
ALTER TABLE CARDS ADD CONSTRAINT fk_cards_account
    FOREIGN KEY (account_id) REFERENCES ACCOUNTS(account_id);
ALTER TABLE LOANS ADD CONSTRAINT fk_loans_customer
    FOREIGN KEY (customer_id) REFERENCES CUSTOMERS(customer_id);
ALTER TABLE TRANSACTIONS ADD CONSTRAINT fk_transactions_account
    FOREIGN KEY (account_id) REFERENCES ACCOUNTS(account_id);
ALTER TABLE TRANSACTIONS ADD CONSTRAINT fk_transactions_merchant
    FOREIGN KEY (merchant_id) REFERENCES MERCHANTS(merchant_id);


-- ============================================================================
-- PART 2 — date_logic_flag (ACCOUNTS, LOANS, TRANSACTIONS)
-- Marks the ~50% of rows dated earlier than their parent record's creation
-- date. Rows are NEVER deleted; downstream KPIs are reported with and without
-- this flag so the impact remains transparent.
-- ============================================================================

-- 2.1 ACCOUNTS.date_logic_flag
ALTER TABLE ACCOUNTS ADD COLUMN IF NOT EXISTS date_logic_flag BOOLEAN;

UPDATE ACCOUNTS a
SET date_logic_flag = (a.open_date < c.created_at)
FROM CUSTOMERS c
WHERE a.customer_id = c.customer_id;

COMMENT ON COLUMN ACCOUNTS.date_logic_flag IS
  'TRUE when open_date < the owning customer''s created_at (logically impossible in a real bank). ~49.9% of accounts affected (37,408 / 75,000). Rows are NEVER deleted — report metrics both with and without this flag applied.';

-- Verify against Section 8.1 of 01_data_auditing.sql
SELECT
    date_logic_flag,
    COUNT(*) AS row_count,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM ACCOUNTS), 1) AS pct_of_table
FROM ACCOUNTS
GROUP BY date_logic_flag;
-- Finding: TRUE = 49.9% (37,408 rows) — matches Section 8.1


-- 2.2 LOANS.date_logic_flag
ALTER TABLE LOANS ADD COLUMN IF NOT EXISTS date_logic_flag BOOLEAN;

UPDATE LOANS l
SET date_logic_flag = (l.start_date < c.created_at)
FROM CUSTOMERS c
WHERE l.customer_id = c.customer_id;

COMMENT ON COLUMN LOANS.date_logic_flag IS
  'TRUE when start_date < the borrowing customer''s created_at. ~50.2% of loans affected (15,069 / 30,000). Rows are NEVER deleted — report metrics both with and without this flag applied.';

-- Verify against Section 8.2 of 01_data_auditing.sql
SELECT
    date_logic_flag,
    COUNT(*) AS row_count,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM LOANS), 1) AS pct_of_table
FROM LOANS
GROUP BY date_logic_flag;
-- Finding: TRUE = 50.2% (15,069 rows) — matches Section 8.2


-- 2.3 TRANSACTIONS.date_logic_flag
ALTER TABLE TRANSACTIONS ADD COLUMN IF NOT EXISTS date_logic_flag BOOLEAN;

UPDATE TRANSACTIONS t
SET date_logic_flag = (t.transaction_date < a.open_date)
FROM ACCOUNTS a
WHERE t.account_id = a.account_id;

COMMENT ON COLUMN TRANSACTIONS.date_logic_flag IS
  'TRUE when transaction_date < the account''s open_date. ~50.2% of transactions affected (501,669 / 1,000,000). Rows are NEVER deleted — report metrics both with and without this flag applied.';

-- Verify against Section 8.3 of 01_data_auditing.sql
SELECT
    date_logic_flag,
    COUNT(*) AS row_count,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM TRANSACTIONS), 1) AS pct_of_table
FROM TRANSACTIONS
GROUP BY date_logic_flag;
-- Finding: TRUE = 50.2% (501,669 rows) — matches Section 8.3


-- ============================================================================
-- PART 3 — city_country_synthetic_flag (BRANCHES)
-- BRANCHES.city / BRANCHES.country were positionally concatenated from a
-- mismatched branch_id export. Constant TRUE makes the caveat queryable and
-- self-documenting in downstream tools like Power BI.
-- ============================================================================

ALTER TABLE BRANCHES ADD COLUMN IF NOT EXISTS city_country_synthetic_flag BOOLEAN DEFAULT TRUE;

UPDATE BRANCHES SET city_country_synthetic_flag = TRUE WHERE city_country_synthetic_flag IS NULL;

COMMENT ON COLUMN BRANCHES.city_country_synthetic_flag IS
  'Always TRUE for every row in this table. city/country were positionally concatenated from a DIFFERENT branch_id set — there is no real ID correspondence between these values and this row''s actual branch_id. Never present as authentic geography for this specific branch.';

-- Verify: 500 / 500 = 100% TRUE
SELECT
    city_country_synthetic_flag,
    COUNT(*) AS row_count
FROM BRANCHES
GROUP BY city_country_synthetic_flag;


-- ============================================================================
-- PART 4 — Final Verification
-- ============================================================================

SELECT table_name, column_name, data_type, is_nullable
FROM INFORMATION_SCHEMA.COLUMNS
WHERE table_name IN ('ACCOUNTS', 'LOANS', 'TRANSACTIONS', 'BRANCHES')
  AND column_name IN ('DATE_LOGIC_FLAG', 'CITY_COUNTRY_SYNTHETIC_FLAG')
ORDER BY table_name, column_name;

SELECT constraint_name, constraint_type, table_name
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
WHERE table_schema = 'PUBLIC'
ORDER BY table_name, constraint_type;
