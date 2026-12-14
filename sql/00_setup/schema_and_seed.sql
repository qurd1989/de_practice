-- 00_setup/schema_and_seed.sql
-- Rebuilds the PostgreSQL practice database objects from scratch.
-- Practice data only. Running this file RESETS these tables.

DROP TABLE IF EXISTS transactions;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS source_accts;
DROP TABLE IF EXISTS warehouse_accts;
DROP TABLE IF EXISTS txn_types;
DROP TABLE IF EXISTS employees;

CREATE TABLE customers (
    customer_id  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name   VARCHAR(50)  NOT NULL,
    last_name    VARCHAR(50)  NOT NULL,
    email        VARCHAR(100) NOT NULL UNIQUE,
    created_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE transactions (
    transaction_id    INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id       INT           NOT NULL REFERENCES customers(customer_id),
    amount            NUMERIC(12,2) NOT NULL,
    transaction_type  VARCHAR(20)   NOT NULL,
    transaction_date  TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Reconciliation practice tables (FULL JOIN lesson)
CREATE TABLE source_accts    (acct_id INT, balance NUMERIC(12,2));
CREATE TABLE warehouse_accts (acct_id INT, balance NUMERIC(12,2));

-- Seed data (placeholder last names and emails; Nora has no transactions)
INSERT INTO customers (first_name, last_name, email) VALUES
  ('Elmar', 'Test', 'elmar@example.com'),
  ('Sofia', 'Test', 'sofia@example.com'),
  ('James', 'Test', 'james@example.com'),
  ('Priya', 'Test', 'priya@example.com'),
  ('Nora',  'Test', 'nora@example.com');

INSERT INTO transactions (customer_id, amount, transaction_type) VALUES
  (1,  500.00, 'deposit'),
  (1,  120.50, 'withdrawal'),
  (2, 2500.00, 'deposit'),
  (2,   75.25, 'withdrawal'),
  (2,  300.00, 'deposit'),
  (3, 1000.00, 'deposit'),
  (4,   45.00, 'withdrawal'),
  (4,  900.00, 'deposit'),
  (4,  200.00, 'withdrawal');

INSERT INTO source_accts    VALUES (101, 500.00), (102, 800.00), (103, 50.00);
INSERT INTO warehouse_accts VALUES (102, 800.00), (103, 50.00), (104, 999.00);
-- helper tables used in the join lessons
CREATE TABLE txn_types (txn_type VARCHAR(20));
INSERT INTO txn_types VALUES ('deposit'), ('withdrawal');

CREATE TABLE employees (emp_id INT PRIMARY KEY, name VARCHAR(50), manager_id INT);
INSERT INTO employees VALUES (1,'Anna',NULL),(2,'Ben',1),(3,'Cara',1),(4,'Dan',2);