-- Retail Analytics - draft queries for the Q4 FY2025-26 review
-- Please check before I send the numbers to the zonal heads.

-- Query 1: customers who transacted in Jan to Mar 2026, with contact details for the call list
SELECT c.customer_name, c.mobile_number, b.region, COUNT(*) AS txn_count
FROM rbdm.fact_transaction t
JOIN rbdm.dim_customer c ON c.customer_key = t.customer_key
JOIN rbdm.dim_branch b ON b.branch_code = c.home_branch_code
WHERE YEAR(t.txn_timestamp) = 2026 AND MONTH(t.txn_timestamp) IN (1, 2, 3)
GROUP BY c.customer_name, c.mobile_number, b.region;

-- Query 2: active customers by region for Q4
SELECT b.region, COUNT(DISTINCT t.customer_key) AS active_customers
FROM rbdm.fact_transaction t
JOIN rbdm.dim_customer c ON c.customer_key = t.customer_key
JOIN rbdm.dim_branch b ON b.branch_code = c.home_branch_code
WHERE t.txn_date_key >= '2026-01-01'
GROUP BY b.region;

-- Query 3: total savings balance for March 2026
SELECT SUM(f.ledger_balance_inr) AS sa_balance
FROM rbdm.fact_account_daily_balance f
JOIN rbdm.dim_product p ON p.product_code = f.product_code
WHERE p.product_sub_type = 'SA'
  AND f.date_key BETWEEN 20260301 AND 20260331;

-- Query 4: GNPA for March 2026
SELECT SUM(CASE WHEN l.is_npa = 'Y' THEN l.principal_outstanding_inr ELSE 0 END) * 1.0
       / SUM(l.principal_outstanding_inr) AS gnpa
FROM rbdm.fact_loan_monthly l
WHERE l.month_end_date_key = 20260331;

-- Query 5: dormant accounts by branch
SELECT a.branch_code, COUNT(*) AS dormant_accounts
FROM rbdm.dim_account a
WHERE a.account_status = 'Dormant'
GROUP BY a.branch_code, a.acct_type;
