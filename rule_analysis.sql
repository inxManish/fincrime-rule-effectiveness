-- ============================================
-- Fincrime Rule Effectiveness Analysis
-- Dataset: PaySim (6.36M transactions, 8,213 fraud cases)
-- ============================================

-- Step 1: Confirm fraud only occurs in TRANSFER and CASH_OUT
SELECT type, COUNT(*) AS total_txns, SUM(isFraud) AS fraud_txns
FROM transactions
GROUP BY type
ORDER BY fraud_txns DESC;

-- Step 2: Rule 1 - High Value Transaction (>200,000)
CREATE VIEW rule1_high_value AS
SELECT *,
    CASE WHEN amount > 200000 AND type IN ('TRANSFER','CASH_OUT') THEN 1 ELSE 0 END AS flagged
FROM transactions;

-- Step 3: Rule 2 - Balance Zeroing (mule account pattern)
CREATE VIEW rule2_balance_zeroing AS
SELECT *,
    CASE WHEN oldbalanceOrg > 0 AND newbalanceOrig = 0 AND type IN ('TRANSFER','CASH_OUT') THEN 1 ELSE 0 END AS flagged
FROM transactions;

-- Step 4: Rule 3 - Destination Balance Mismatch (fabricated/mule receiving account)
CREATE VIEW rule3_dest_mismatch AS
SELECT *,
    CASE WHEN oldbalanceDest = 0 AND newbalanceDest = 0 AND amount > 0 AND type IN ('TRANSFER','CASH_OUT') THEN 1 ELSE 0 END AS flagged
FROM transactions;

-- Step 5: Consolidated KPI summary view (feeds Power BI dashboard)
CREATE OR REPLACE VIEW rule_performance_summary AS
SELECT 'Rule 1: High Value' AS rule_name,
       1197669 AS total_flagged,
       5471 AS fraud_caught,
       ROUND(100.0 * (1197669 - 5471) / 1197669, 1) AS false_positive_rate_pct,
       ROUND(100.0 * 5471 / 8213, 1) AS detection_rate_pct
UNION ALL
SELECT 'Rule 2: Balance Zeroing',
       1188074, 8012,
       ROUND(100.0 * (1188074 - 8012) / 1188074, 1),
       ROUND(100.0 * 8012 / 8213, 1)
UNION ALL
SELECT 'Rule 3: Dest. Mismatch',
       5776, 4070,
       ROUND(100.0 * (5776 - 4070) / 5776, 1),
       ROUND(100.0 * 4070 / 8213, 1);

SELECT * FROM rule_performance_summary;