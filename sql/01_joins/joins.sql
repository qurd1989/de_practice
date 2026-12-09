-- 01_joins/joins.sql
-- Join patterns on the practice database (see 00_setup/schema_and_seed.sql)

-- ===== Section 1: LEFT JOIN patterns =====

-- 1.1 Count per customer, keeping customers with zero transactions.
-- RIGHT: COUNT(column) ignores NULLs, so unmatched customers get 0.
SELECT c.first_name, COUNT(t.transaction_id) AS txn_count
FROM customers c
LEFT JOIN transactions t ON c.customer_id = t.customer_id
GROUP BY c.first_name;
-- WRONG: COUNT(*) counts the NULL-filled row, so a customer with no
-- transactions shows 1.

-- 1.2 Filter the right table inside ON, not WHERE.
-- RIGHT: ON decides which transactions attach, so customers with no
-- deposits still appear with 0.
SELECT c.first_name, COUNT(t.transaction_id) AS deposit_count
FROM customers c
LEFT JOIN transactions t
  ON c.customer_id = t.customer_id AND t.transaction_type = 'deposit'
GROUP BY c.first_name;
-- WRONG: the same condition in WHERE deletes the NULL rows, which
-- silently turns the LEFT JOIN into an INNER JOIN.

-- 1.3 Anti-join: customers with no transactions.
-- Test the right table's primary key for NULL.
SELECT c.first_name
FROM customers c
LEFT JOIN transactions t ON c.customer_id = t.customer_id
WHERE t.transaction_id IS NULL;
-- Why LEFT JOIN: An INNER JOIN would drop customers who have no transactions, so Nora would disappear and the anti-join could not find her.

-- ===== Section 2: FULL JOIN reconciliation =====

-- 2.1 Find accounts missing on either side (source vs warehouse).
SELECT s.acct_id AS source_id, w.acct_id AS warehouse_id
FROM source_accts s
FULL JOIN warehouse_accts w ON s.acct_id = w.acct_id
WHERE s.acct_id IS NULL OR w.acct_id IS NULL;
-- source_id 101 = missing in warehouse; warehouse_id 104 = extra in warehouse.