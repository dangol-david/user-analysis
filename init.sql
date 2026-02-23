-- Create the master partitioned table
CREATE TABLE daily_user_activity (
    activity_date DATE NOT NULL,
    account_id BIGINT NOT NULL,
    kyc VARCHAR(50),
    registration_date TIMESTAMP,
    gender VARCHAR(10),
    age INT,
    merchant_txn_count INT,
    merchant_txn_amount NUMERIC(15,2),
    merchant_revenue NUMERIC(15,2),
    merchant_number_of_service INT,
    txn_count INT,
    txn_amount NUMERIC(15,2),
    txn_revenue NUMERIC(15,2),
    load_type VARCHAR(100),
    load_amount NUMERIC(15,2),
    load_count INT,
    withdraw_count INT,
    withdraw_amount NUMERIC(15,2),
    withdraw_revenue NUMERIC(15,2),
    device_model VARCHAR(100),
    PRIMARY KEY (activity_date, account_id) 
) PARTITION BY RANGE (activity_date);

-- Create indexes for performance
CREATE INDEX idx_daily_activity_account_id ON daily_user_activity (account_id);

-- Create partition for the current month (February 2026)
CREATE TABLE daily_user_activity_y2026m02 PARTITION OF daily_user_activity
    FOR VALUES FROM ('2026-02-01') TO ('2026-03-01');

-- Create partition for next month (March 2026)
CREATE TABLE daily_user_activity_y2026m03 PARTITION OF daily_user_activity
    FOR VALUES FROM ('2026-03-01') TO ('2026-04-01');