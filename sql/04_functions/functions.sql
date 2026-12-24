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
-- nullif: returns null when the two values are equal; useful for turning sentinel values or zero denominators into null

-- 9. safe division. 0 becomes null so no crash (returns null)
SELECT 10 / NULLIF(0, 0);

-- 10. -1 means "no value" here. nullif makes it null so avg skips it (15)
SELECT AVG(NULLIF(x, -1)) FROM (VALUES (10), (20), (-1)) AS t(x);

-- 11. withdrawal percent per customer. nullif saves nora (0 transactions)
-- * 100.0 so we dont lose decimals
SELECT c.first_name,
       SUM(CASE WHEN t.transaction_type = 'withdrawal' THEN 1 ELSE 0 END) * 100.0
         / NULLIF(COUNT(t.transaction_id), 0) AS withdrawal_pct
FROM customers c
LEFT JOIN transactions t ON c.customer_id = t.customer_id
GROUP BY c.customer_id, c.first_name
ORDER BY c.first_name;

-- 12. all three together: coalesce + case + nullif
-- case with no else gives null, sum and count skip nulls, so case works like a filter
SELECT c.first_name,
       COALESCE(SUM(CASE WHEN t.transaction_type = 'deposit' THEN t.amount END), 0) AS deposits,
       COALESCE(SUM(CASE WHEN t.transaction_type = 'withdrawal' THEN t.amount END), 0) AS withdrawals,
       100.0 * COUNT(CASE WHEN t.transaction_type = 'withdrawal' THEN 1 END)
             / NULLIF(COUNT(t.transaction_id), 0) AS withdrawal_pct
FROM customers c
LEFT JOIN transactions t ON c.customer_id = t.customer_id
GROUP BY c.customer_id, c.first_name
ORDER BY c.first_name;

-- text functions

-- 13. upper, lower, concat. the ' ' is its own piece of text, without it: sofiamartinez
SELECT UPPER('sofia'), LOWER('SOFIA'), CONCAT('sofia', ' ', 'martinez');

-- 14. concat skips nulls, || returns null if any piece is null
SELECT CONCAT('Sofia', ' ', NULL) AS with_concat,
       'Sofia' || ' ' || NULL AS with_pipes;

-- 15. profile a column. count(*) = all rows, count(col) skips nulls
SELECT COUNT(*) AS total_rows,
       COUNT(last_name) AS has_last_name,
       COUNT(*) - COUNT(last_name) AS missing
FROM (VALUES ('Test'), (NULL)) AS sample_customers(last_name);

-- text cleanup: length, substring, trim, hidden spaces

-- 16. length counts every char, spaces too. 9 raw, 5 trimmed
SELECT LENGTH('  Sofia  ') AS len_raw,
       LENGTH(TRIM('  Sofia  ')) AS len_trimmed;

-- 17. substring(text, start, count). start at 1, not 0
SELECT SUBSTRING('ACCT-12345', 1, 4) AS first_four;

-- 18. find values with hidden spaces. length changes after trim
SELECT x
FROM (VALUES ('Sofia'), ('  Sofia  '), ('James ')) AS t(x)
WHERE LENGTH(x) <> LENGTH(TRIM(x));

-- 19. = checks every char so trailing space breaks it. returns false
SELECT 'James ' = 'James' AS is_equal;

-- 20. trim both sides in the join so padded james still matches (2 rows)
SELECT c.name, b.amount
FROM (VALUES ('James '), ('Sofia')) AS c(name)
JOIN (VALUES ('James', 100), ('Sofia', 200)) AS b(name, amount)
  ON TRIM(c.name) = TRIM(b.name);

-- 21. -1 placeholder skews the avg. 23 without nullif, 35 with it
SELECT AVG(age) AS wrong_avg,
       AVG(NULLIF(age, -1)) AS clean_avg
FROM (VALUES (30), (40), (-1)) AS t(age);