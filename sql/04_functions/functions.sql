-- sql functions practice (de_practice db)

-- coalesce: returns the first value in the list that is not null

-- 1. simplest, first non-null wins
SELECT COALESCE(NULL, 'no value');
SELECT COALESCE(5, 99);

-- 2. nora has no transactions so her sum is null. coalesce makes it 0
-- null = unknown, 0 = zero. check with the business before doing this
SELECT c.first_name, COALESCE(SUM(t.amount), 0) AS total
FROM customers c
LEFT JOIN transactions t ON c.customer_id = t.customer_id
GROUP BY c.customer_id, c.first_name
ORDER BY c.first_name;

-- 3. sum, avg, count(col) skip nulls. count(*) counts rows
-- expected: 30, 15, 2, 3
SELECT SUM(x), AVG(x), COUNT(x), COUNT(*)
FROM (VALUES (10), (20), (NULL)) AS t(x);

-- 4. functions run inside out
-- avg skips the null (15), coalesce first turns it into 0 so the avg drops to 10
SELECT AVG(x) AS avg_skip_null, AVG(COALESCE(x, 0)) AS avg_null_as_zero
FROM (VALUES (10), (20), (NULL)) AS t(x);

-- case: if/else inside the query. sits in the select list like another column

-- 5. label each txn. first true when wins
SELECT transaction_id, amount,
       CASE
         WHEN transaction_type IS NULL THEN 'missing'
         WHEN transaction_type = 'deposit' THEN 'in'
         WHEN transaction_type = 'withdrawal' THEN 'out'
         ELSE 'other'
       END AS direction
FROM transactions;

-- 6. tiers. watch >= vs >, order matters, else handles the remaining rows
SELECT transaction_id, amount,
       CASE
         WHEN amount >= 1000 THEN 'large'
         WHEN amount >= 100  THEN 'medium'
         ELSE 'small'
       END AS size
FROM transactions;

-- 7. real balance. deposits add, withdrawals subtract
SELECT c.first_name,
       SUM(CASE WHEN t.transaction_type = 'deposit' THEN t.amount WHEN t.transaction_type = 'withdrawal' THEN -t.amount ELSE 0 END) AS balance
FROM customers c
JOIN transactions t ON c.customer_id = t.customer_id
GROUP BY c.customer_id, c.first_name
ORDER BY c.first_name;

-- 8. count only deposits. 1 for deposit, 0 for the rest, then sum
-- left join: nora gets 0 not null (case sees null, falls to else 0)
SELECT c.first_name,
       SUM(CASE WHEN t.transaction_type = 'deposit' THEN 1 ELSE 0 END) AS deposits
FROM customers c
LEFT JOIN transactions t ON c.customer_id = t.customer_id
GROUP BY c.customer_id, c.first_name
ORDER BY c.first_name;