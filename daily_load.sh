#!/bin/bash

if [ "$#" -ne 2 ]; then
    echo "Usage: ./daily_load.sh <path_to_csv_file> <YYYY-MM-DD>"
    echo "Example: ./daily_load.sh ./data/daily_data_02_22.csv 2026-02-22"
    exit 1
fi

SOURCE_CSV=$1
ACTIVITY_DATE=$2
TARGET_CSV="./data/current_load.csv"

echo "Copying $SOURCE_CSV to Docker data folder..."
cp "$SOURCE_CSV" "$TARGET_CSV"

echo "Loading data for $ACTIVITY_DATE into PostgreSQL..."

docker exec -i analytics_db psql -U admin -d user_analytics <<EOF
BEGIN;

SET datestyle = 'ISO, DMY';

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

COPY staging_daily_load FROM '/app/data/current_load.csv' WITH (FORMAT csv, HEADER true, NULL '');

INSERT INTO daily_user_activity (
    activity_date, account_id, kyc, registration_date, gender, age, 
    merchant_txn_count, merchant_txn_amount, merchant_revenue, merchant_number_of_service, 
    txn_count, txn_amount, txn_revenue, load_type, load_amount, load_count, 
    withdraw_count, withdraw_amount, withdraw_revenue, device_model
)
SELECT DISTINCT ON (Account_ID) -- Deduplicates the CSV on the fly
    '$ACTIVITY_DATE'::DATE AS activity_date,
    Account_ID, kyc, Registration_date, gender, age, 
    Merchant_txn_count, Merchant_txn_amount, Merchant_revenue, Merchant_number_of_service, 
    txn_count, txn_amount, txn_revenue, load_type, load_amount, load_count, 
    withdraw_count, withdraw_amount, withdraw_revenue, device_model
FROM staging_daily_load
ORDER BY Account_ID, Merchant_txn_amount DESC NULLS LAST -- Keeps the row with the highest txn_amount if there is a duplicate
ON CONFLICT (activity_date, account_id) DO UPDATE SET
    merchant_txn_amount = EXCLUDED.merchant_txn_amount,
    txn_amount = EXCLUDED.txn_amount;

COMMIT;
EOF

echo "✅ Success! Data for $ACTIVITY_DATE has been loaded."