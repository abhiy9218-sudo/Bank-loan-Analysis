DROP TABLE IF EXISTS banking_transactions;
-- creating table 
CREATE TABLE banking_transactions (
    transaction_id VARCHAR(20) PRIMARY KEY,
    customer_id VARCHAR(20) NOT NULL,
    transaction_date DATE,
    transaction_time TIME,
    account_type VARCHAR(50),
    transaction_type VARCHAR(50),
    transaction_amount NUMERIC(15,2),
    transaction_direction VARCHAR(10),
    account_balance NUMERIC(15,2),
    merchant_category VARCHAR(100),
    state VARCHAR(50),
    credit_score INTEGER,
    has_loan INTEGER,
    loan_type VARCHAR(50),
    emi_amount NUMERIC(15,2),
    transaction_status VARCHAR(20),
    channel VARCHAR(50),
    kyc_status VARCHAR(20),
    is_fraud INTEGER,
    transaction_hour INTEGER
);

select * from banking_transactions;

COPY banking_transactions(
     transaction_id,
	 customer_id,
	 transaction_date,
	 transaction_time,
	 account_type, 
	 transaction_amount, 
	 transaction_direction,
	 account_balance,
	 merchant_category,
	 state,
	 credit_score,
	 has_loan,
	 loan_type,
	 emi_amount,
	 transaction_status,
	 channel,
	 kyc_status,
	 is_fraud,
	 transaction_hour
)
FROM 'C:\Project_Dataset\indian_banking_transactions.csv'
DELIMITER ','
CSV HEADER;

-- loading dddd
copy banking_transactions
FROM 'C:\Project_Dataset\indian_banking_transactions.csv'
WITH (
    FORMAT CSV,
    HEADER TRUE,
    DELIMITER ',',
    ENCODING 'UTF8'
);

-- creating Customer Segmentation Base Table
DROP MATERIALIZED VIEW IF EXISTS customer_segmentation_base;

CREATE MATERIALIZED VIEW customer_segmentation_base AS
SELECT
    customer_id,

    MAX(transaction_date) AS last_transaction_date,

    DATE '2024-01-02' - MAX(transaction_date) AS recency_days,

    COUNT(transaction_id) AS transaction_frequency,

    SUM(transaction_amount) AS total_transaction_amount,

    AVG(transaction_amount) AS avg_transaction_amount,

    AVG(account_balance) AS avg_account_balance,

    AVG(credit_score) AS avg_credit_score,

    SUM(CASE
        WHEN transaction_direction='Credit'
        THEN transaction_amount
        ELSE 0
    END) AS total_credit_amount,

    SUM(CASE
        WHEN transaction_direction='Debit'
        THEN transaction_amount
        ELSE 0
    END) AS total_debit_amount,

    MAX(has_loan) AS has_loan,

    MAX(emi_amount) AS max_emi_amount,

    COUNT(CASE
        WHEN is_fraud=1 THEN 1
    END) AS fraud_transactions

FROM banking_transactions
GROUP BY customer_id;

-- Creating RFM Scores
DROP MATERIALIZED VIEW IF EXISTS customer_rfm_segments;

CREATE MATERIALIZED VIEW customer_rfm_segments AS

WITH rfm AS (

SELECT
    *,

    6 - NTILE(5) OVER(
        ORDER BY recency_days ASC
    ) AS recency_score,

    NTILE(5) OVER(
        ORDER BY transaction_frequency
    ) AS frequency_score,

    NTILE(5) OVER(
        ORDER BY total_transaction_amount
    ) AS monetary_score

FROM customer_segmentation_base

)

SELECT
    *,

    recency_score +
    frequency_score +
    monetary_score AS total_rfm_score,

    CASE

        WHEN recency_score >= 4
         AND frequency_score >= 4
         AND monetary_score >= 4
        THEN 'Champions'

        WHEN recency_score >= 3
         AND frequency_score >= 4
        THEN 'Loyal Customers'

        WHEN recency_score <= 2
         AND frequency_score >= 4
        THEN 'At Risk'

        WHEN recency_score <= 2
         AND frequency_score <= 2
        THEN 'Inactive Customers'

        ELSE 'Regular Customers'

    END AS rfm_segment

FROM rfm;

-- segment summary 
SELECT
    rfm_segment,
    COUNT(*) AS total_customers,
    ROUND(AVG(total_transaction_amount),2) AS avg_customer_value,
    ROUND(AVG(avg_account_balance),2) AS avg_balance,
    ROUND(AVG(avg_credit_score),2) AS avg_credit_score
FROM customer_rfm_segments
GROUP BY rfm_segment
ORDER BY total_customers DESC;

-- Top Valuable Customers 
SELECT
    customer_id,
    total_transaction_amount,
    avg_account_balance,
    avg_credit_score
FROM customer_segmentation_base
ORDER BY total_transaction_amount DESC
LIMIT 20;

--State-wise Customer Analysis
SELECT
    state,
    COUNT(DISTINCT customer_id) AS customers,
    SUM(transaction_amount) AS transaction_value
FROM banking_transactions
GROUP BY state
ORDER BY transaction_value DESC;

-- Channel Analysis
SELECT
    channel,
    COUNT(*) AS transactions,
    SUM(transaction_amount) AS total_amount
FROM banking_transactions
GROUP BY channel
ORDER BY transactions DESC;

-- Fraud Analysis
SELECT
    COUNT(*) AS fraud_transactions,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM banking_transactions),
        2
    ) AS fraud_rate
FROM banking_transactions
WHERE is_fraud = 1;

