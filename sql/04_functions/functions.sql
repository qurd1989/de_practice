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