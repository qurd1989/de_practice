-- subqueries practice (de_practice db)
-- inner query runs first, outer query uses the result

-- 1. scalar subquery: inner returns ONE value
-- transactions above the average amount (avg is 626.75)
SELECT transaction_id, amount
FROM transactions
WHERE amount > (SELECT AVG(amount) FROM transactions);

-- 2. list subquery with IN: inner returns MANY values
-- customers who made at least one deposit, one row per customer
SELECT first_name
FROM customers
WHERE customer_id IN (SELECT customer_id FROM transactions WHERE transaction_type = 'deposit');

-- 3. same question with a join, sofia shows up twice
-- need distinct to get the same result as #2
SELECT DISTINCT c.first_name
FROM customers c
JOIN transactions t ON t.customer_id = c.customer_id
WHERE t.transaction_type = 'deposit';

-- 4. NOT IN: customers with no withdrawal (james and nora)
SELECT * FROM customers
WHERE customer_id NOT IN (SELECT customer_id FROM transactions WHERE transaction_type = 'withdrawal');

-- 5. the NOT IN trap: one NULL in the list = zero rows, no error
SELECT * FROM customers WHERE customer_id NOT IN (1, 2, NULL);

-- 6. three layers: customers with at least one transaction above the average
-- innermost = average, middle = customer ids, outer = names
SELECT first_name
FROM customers
WHERE customer_id IN (
    SELECT customer_id
    FROM transactions
    WHERE amount > (SELECT AVG(amount) FROM transactions)
);