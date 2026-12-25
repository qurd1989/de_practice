-- keys and constraints demo. throwaway tables, all start with demo_

-- drop children first, parents after, because of the foreign key
DROP TABLE IF EXISTS demo_payments;
DROP TABLE IF EXISTS demo_accounts;
DROP TABLE IF EXISTS demo_users;
DROP TABLE IF EXISTS demo_balances;

-- primary key: unique and never null, one per table
CREATE TABLE demo_accounts (account_id INTEGER PRIMARY KEY, owner TEXT);
INSERT INTO demo_accounts VALUES (1, 'Sofia');
-- fails: duplicate key value violates unique constraint
-- INSERT INTO demo_accounts VALUES (1, 'James');
-- fails: null value violates not-null constraint
-- INSERT INTO demo_accounts VALUES (NULL, 'Priya');

-- foreign key: account_id must exist in demo_accounts
-- on delete cascade: deleting the account deletes its payments too
CREATE TABLE demo_payments (
    payment_id INTEGER PRIMARY KEY,
    account_id INTEGER NOT NULL REFERENCES demo_accounts (account_id) ON DELETE CASCADE,
    amount NUMERIC(10,2)
);
INSERT INTO demo_payments VALUES (1, 1, 100.00);
-- fails: key (account_id)=(99) is not present in demo_accounts
-- INSERT INTO demo_payments VALUES (2, 99, 50.00);

-- cascade in action: payment 1 goes away with account 1 (0 rows)
DELETE FROM demo_accounts WHERE account_id = 1;
SELECT * FROM demo_payments;

-- unique: no repeated emails, but nulls are allowed (many)
CREATE TABLE demo_users (user_id INTEGER PRIMARY KEY, email TEXT UNIQUE);
INSERT INTO demo_users VALUES (1, 'sofia@example.com');
-- fails: duplicate email
-- INSERT INTO demo_users VALUES (2, 'sofia@example.com');
INSERT INTO demo_users VALUES (3, NULL);
INSERT INTO demo_users VALUES (4, NULL);
SELECT * FROM demo_users;

-- not null and check
CREATE TABLE demo_balances (
    account_id INTEGER PRIMARY KEY,
    owner TEXT NOT NULL,
    balance NUMERIC(12,2) CHECK (balance >= 0)
);
INSERT INTO demo_balances VALUES (1, 'Sofia', 500.00);
-- fails: owner is null
-- INSERT INTO demo_balances VALUES (2, NULL, 100.00);
-- fails: balance is negative
-- INSERT INTO demo_balances VALUES (3, 'James', -50.00);
SELECT * FROM demo_balances;