CREATE DATABASE fintech_fraud;
USE fintech_fraud;

show tables;

-- =====================================================
-- FINTECH FRAUD DETECTION REPORT (FINAL SQL SCRIPT)
-- =====================================================

-- =========================
-- 1. MASTER JOIN
-- =========================
SELECT 
    t.txn_id,
    t.account_id,
    t.amount,
    t.txn_type,
    t.txn_date,
    t.merchant_id,
    f.fraud_flag,
    a.account_status,
    a.bank_name,
    a.account_id,
    c.cid,
    d.device_type,
    d.login_location,
    d.device_id,
    m.merchant_name,
    m.category,
    p.payment_status
FROM transactions_cleaned t
LEFT JOIN fraud_alerts_cleaned f ON t.txn_id = f.txn_id
LEFT JOIN accounts_cleaned a ON t.account_id = a.account_id
LEFT JOIN customers_cleaned c ON a.cid = c.cid
LEFT JOIN devices_cleaned d ON d.account_id = a.account_id
LEFT JOIN merchants_cleaned m ON t.merchant_id = m.merchant_id
LEFT JOIN payments_cleaned p ON t.txn_id = p.txn_id;


-- =========================
-- 2. KPI QUERIES
-- =========================
SELECT COUNT(*) AS total_transactions FROM transactions_cleaned;

SELECT COUNT(*) AS fraud_transactions 
FROM fraud_alerts_cleaned 
WHERE fraud_flag = 1;

SELECT SUM(t.amount) AS fraud_amount
FROM transactions_cleaned t
JOIN fraud_alerts_cleaned f 
ON t.txn_id = f.txn_id
WHERE f.fraud_flag = 1;

SELECT 
    COUNT(CASE WHEN f.fraud_flag = 1 THEN 1 END) * 100.0 / COUNT(*) AS fraud_rate
FROM transactions_cleaned t
LEFT JOIN fraud_alerts_cleaned f 
ON t.txn_id = f.txn_id;


-- =========================
-- 3. ANALYSIS
-- =========================
SELECT t.txn_type, COUNT(*) AS fraud_count
FROM transactions_cleaned t
JOIN fraud_alerts_cleaned f 
ON t.txn_id = f.txn_id
WHERE f.fraud_flag = 1
GROUP BY t.txn_type
ORDER BY fraud_count DESC;

SELECT d.device_type, COUNT(*) AS fraud_count
FROM transactions_cleaned t
JOIN fraud_alerts_cleaned f 
ON t.txn_id = f.txn_id
JOIN devices_cleaned d 
ON a.account_id = d.account_id
WHERE f.fraud_flag = 1
GROUP BY d.device_type;

SELECT m.category, COUNT(*) AS fraud_count
FROM transactions_cleaned t
JOIN fraud_alerts_cleaned f 
ON t.txn_id = f.txn_id
JOIN merchants_cleaned m 
ON t.merchant_id = m.merchant_id
WHERE f.fraud_flag = 1
GROUP BY m.category;


-- =========================
-- 4. CUSTOMER INSIGHTS
-- =========================
SELECT t.account_id, SUM(t.amount) AS fraud_amount
FROM transactions_cleaned t
JOIN fraud_alerts_cleaned f 
ON t.txn_id = f.txn_id
WHERE f.fraud_flag = 1
GROUP BY t.account_id
ORDER BY fraud_amount DESC
LIMIT 10;

SELECT a.bank_name, COUNT(*) AS fraud_transactions
FROM transactions_cleaned t
JOIN fraud_alerts_cleaned f 
ON t.txn_id = f.txn_id
JOIN accounts_cleaned a 
ON t.account_id = a.account_id
WHERE f.fraud_flag = 1
GROUP BY a.bank_name;


-- =========================
-- 5. PERFORMANCE
-- =========================
SELECT DATE_TRUNC('month', t.txn_date) AS month,
       COUNT(*) AS fraud_transactions
FROM transactions_cleaned t
JOIN fraud_alerts_cleaned f 
ON t.txn_id = f.txn_id
WHERE f.fraud_flag = 1
GROUP BY month
ORDER BY month;

SELECT DATE_TRUNC('month', t.txn_date) AS month,
       SUM(t.amount) AS fraud_loss
FROM transactions_cleaned t
JOIN fraud_alerts_cleaned f 
ON t.txn_id = f.txn_id
WHERE f.fraud_flag = 1
GROUP BY month;


-- =========================
-- 6. ADVANCED
-- =========================
SELECT p.payment_status, COUNT(*) AS fraud_count
FROM transactions_cleaned t
JOIN fraud_alerts_cleaned f 
ON t.txn_id = f.txn_id
JOIN payments_cleaned p 
ON t.txn_id = p.txn_id
WHERE f.fraud_flag = 1
GROUP BY p.payment_status;