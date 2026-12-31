-- dml basics: insert, update, delete with the preview habit

DROP TABLE IF EXISTS dml_logins;
DROP TABLE IF EXISTS dml_events;
DROP TABLE IF EXISTS dml_orders;

CREATE TABLE dml_orders (
    order_id INTEGER PRIMARY KEY,
    item     TEXT NOT NULL,
    status   TEXT NOT NULL DEFAULT 'new',
    priority TEXT NOT NULL DEFAULT 'high'
);

-- one row with a column list, defaults fill the rest
INSERT INTO dml_orders (order_id, item) VALUES (1, 'laptop');

-- several rows in one statement, DEFAULT keyword in the status slot
INSERT INTO dml_orders (order_id, item, status) VALUES
    (2, 'phone', 'shipped'),
    (3, 'tablet', DEFAULT),
    (4, 'monitor', DEFAULT);

-- update: count the rows first with the same where
SELECT COUNT(*) FROM dml_orders WHERE status = 'new';
UPDATE dml_orders SET priority = 'low' WHERE status = 'new';

-- update two columns on one row
SELECT * FROM dml_orders WHERE order_id = 4;
UPDATE dml_orders SET status = 'cancelled', priority = 'normal' WHERE order_id = 4;

-- delete: count first, then remove that row
SELECT COUNT(*) FROM dml_orders WHERE order_id = 4;
DELETE FROM dml_orders WHERE order_id = 4;

SELECT * FROM dml_orders ORDER BY order_id;

CREATE TABLE dml_events (
    event_id    INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    event_type  TEXT NOT NULL
);

INSERT INTO dml_events (event_id, customer_id, event_type) VALUES
    (1, 10, 'login'),
    (2, 10, 'logout'),
    (3, 11, 'login'),
    (4, 11, 'transfer');

CREATE TABLE dml_logins (
    event_id    INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL
);

-- insert from a query: copy only the login events
INSERT INTO dml_logins (event_id, customer_id)
SELECT event_id, customer_id FROM dml_events WHERE event_type = 'login';

-- same load again, on conflict skips rows already there so it can rerun
INSERT INTO dml_logins (event_id, customer_id)
SELECT event_id, customer_id FROM dml_events WHERE event_type = 'login'
ON CONFLICT (event_id) DO NOTHING;

SELECT * FROM dml_logins ORDER BY event_id;