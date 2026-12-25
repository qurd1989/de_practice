-- bank_accounts: required owner, unique email, balance never negative

DROP TABLE IF EXISTS bank_accounts;

CREATE TABLE bank_accounts (
    account_id INTEGER PRIMARY KEY,
    owner      TEXT NOT NULL,
    email      TEXT UNIQUE,
    balance    NUMERIC(12,2) CHECK (balance >= 0)
);

-- check lets null through (null >= 0 is unknown), so this insert works
INSERT INTO bank_accounts VALUES (1, 'Sofia', 'sofia@example.com', NULL);

-- look first: rows the update will touch
SELECT * FROM bank_accounts WHERE balance IS NULL;

-- fix the data before adding the rule
UPDATE bank_accounts SET balance = 0 WHERE balance IS NULL;

-- now null balances are blocked
ALTER TABLE bank_accounts ALTER COLUMN balance SET NOT NULL;

-- fails: null value violates not-null constraint
-- INSERT INTO bank_accounts VALUES (2, 'James', 'james@example.com', NULL);

SELECT * FROM bank_accounts;