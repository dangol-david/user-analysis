BEGIN;

-- Tell PostgreSQL to expect Day/Month/Year date formats
SET datestyle = 'ISO, DMY';

-- 1. Create a staging table matching your CSV columns exactly
CREATE TEMP TABLE staging_daily_load (
    Account_ID BIGINT,
    kyc VARCHAR(50),
    Registration_date TIMESTAMP,
    gender VARCHAR(10),
    age INT,
    Merchant_txn_count INT,
    Merchant_txn_amount NUMERIC(15,2),
    Merchant_revenue NUMERIC(15,2),
    Merchant_number_of_service INT,
    txn_count INT,
    txn_amount NUMERIC(15,2),
    txn_revenue NUMERIC(15,2),
    load_type VARCHAR(100),
    load_amount NUMERIC(15,2),
    load_count INT,
    withdraw_count INT,
    withdraw_amount NUMERIC(15,2),
    withdraw_revenue NUMERIC(15,2),
    device_model VARCHAR(100)
) ON COMMIT DROP;

-- 2. Copy data from the CSV file mapped inside the Docker container
-- (The NULL '' handles empty values in your CSV)
COPY staging_daily_load FROM '/app/data/daily_data.csv' WITH (FORMAT csv, HEADER true, NULL '');

-- 3. Insert into the main daily_user_activity table
INSERT INTO daily_user_activity (
    activity_date, account_id, kyc, registration_date, gender, age, 
    merchant_txn_count, merchant_txn_amount, merchant_revenue, merchant_number_of_service, 
    txn_count, txn_amount, txn_revenue, load_type, load_amount, load_count, 
    withdraw_count, withdraw_amount, withdraw_revenue, device_model
)
SELECT 
    '2026-02-21'::DATE AS activity_date,
    Account_ID, kyc, Registration_date, gender, age, 
    Merchant_txn_count, Merchant_txn_amount, Merchant_revenue, Merchant_number_of_service, 
    txn_count, txn_amount, txn_revenue, load_type, load_amount, load_count, 
    withdraw_count, withdraw_amount, withdraw_revenue, device_model
FROM staging_daily_load
ON CONFLICT (activity_date, account_id) DO NOTHING;

COMMIT;