-- aggregation + group by practice (de_practice db)
-- aggregate collapses many rows into one. plain column next to it must be in group by

-- 1. whole table is one group, no group by needed
SELECT SUM(amount) FROM transactions;

-- 2. total per customer id
SELECT customer_id, SUM(amount)
FROM transactions
GROUP BY customer_id
ORDER BY customer_id;

-- 3. total per customer with names. inner join so nora is out (no transactions)
-- group by customer_id too, in case two customers share a first name
SELECT c.first_name, SUM(t.amount)
FROM transactions t
INNER JOIN customers c ON t.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name
ORDER BY c.first_name;

-- 4. breakdown by type, finer grain (one row per customer per type)
-- every plain column in select goes in group by, the SUM does not
SELECT c.first_name, t.transaction_type, SUM(t.amount)
FROM transactions t
INNER JOIN customers c ON t.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, t.transaction_type
ORDER BY c.first_name, t.transaction_type;

-- note: sum treats withdrawals as positive, so this is not a real balance :)
-- fix later with CASE (functions lesson)

-- 5. count per customer, nora shows 0 (left join keeps her)
-- count the t column, not *, otherwise her null row gets counted as 1
SELECT c.first_name, COUNT(t.transaction_id)
FROM customers c
LEFT JOIN transactions t ON c.customer_id = t.customer_id
GROUP BY c.customer_id, c.first_name
ORDER BY c.first_name;

-- 6. having filters groups after counting. where runs before group by
-- customers with more than 2 transactions (priya and sofia)
SELECT c.first_name, COUNT(t.transaction_id)
FROM customers c
LEFT JOIN transactions t ON c.customer_id = t.customer_id
GROUP BY c.customer_id, c.first_name
HAVING COUNT(t.transaction_id) > 2;

-- 7. deposits and withdrawals as two columns per customer (pivot with conditional counts)
-- left join keeps nora, case gives null when the type doesn't match, count skips nulls so she gets 0
SELECT c.first_name,
       COUNT(CASE WHEN t.transaction_type = 'deposit' THEN 1 END) AS deposits,
       COUNT(CASE WHEN t.transaction_type = 'withdrawal' THEN 1 END) AS withdrawals
FROM customers c
LEFT JOIN transactions t ON c.customer_id = t.customer_id
GROUP BY c.customer_id, c.first_name
ORDER BY c.first_name;


-- 8. total withdrawals per customer, 0 for customers with none
-- type filter lives in the on clause so the left join keeps every customer
SELECT c.first_name,
       COALESCE(SUM(t.amount), 0) AS total_withdrawn
FROM customers c
LEFT JOIN transactions t
       ON c.customer_id = t.customer_id
      AND t.transaction_type = 'withdrawal'
GROUP BY c.customer_id, c.first_name
ORDER BY c.first_name;