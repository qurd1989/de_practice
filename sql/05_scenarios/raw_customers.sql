-- raw_customers: customer names as received from the source, unmodified

-- drop first so the script can be rerun
DROP TABLE IF EXISTS raw_customers;

CREATE TABLE raw_customers (
    raw_id INTEGER,
    name   TEXT
);

-- sample rows with typical source issues: padding, mixed case, empty text, 'N/A', NULL
INSERT INTO raw_customers (raw_id, name) VALUES
    (1, '  sofia '),
    (2, 'JAMES'),
    (3, ''),
    (4, 'N/A'),
    (5, NULL);