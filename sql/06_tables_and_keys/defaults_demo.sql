-- defaults demo: demo_orders and customer_events

DROP TABLE IF EXISTS demo_orders;

CREATE TABLE demo_orders (
    order_id   INTEGER PRIMARY KEY,
    item       TEXT NOT NULL,
    status     TEXT DEFAULT 'new',
    created_at TIMESTAMP DEFAULT NOW()
);

-- status and created_at left out, defaults fill them
INSERT INTO demo_orders (order_id, item) VALUES (1, 'laptop');

-- explicit null beats the default
INSERT INTO demo_orders (order_id, item, status) VALUES (2, 'phone', NULL);

-- DEFAULT keyword hands the choice back to the table
INSERT INTO demo_orders (order_id, item, status) VALUES (3, 'tablet', DEFAULT);

-- new column, existing rows get the default
ALTER TABLE demo_orders ADD COLUMN priority TEXT DEFAULT 'normal';

-- changing the default only affects future inserts
ALTER TABLE demo_orders ALTER COLUMN priority SET DEFAULT 'high';
INSERT INTO demo_orders (order_id, item) VALUES (4, 'monitor');

-- reset one row to the current default
UPDATE demo_orders SET priority = DEFAULT WHERE order_id = 1;

SELECT * FROM demo_orders ORDER BY order_id;

DROP TABLE IF EXISTS customer_events;

CREATE TABLE customer_events (
    event_id    INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    event_type  TEXT NOT NULL DEFAULT 'login' CHECK (event_type IN ('login', 'logout', 'transfer')),
    created_at  TIMESTAMP NOT NULL DEFAULT NOW()
);

-- event_type and created_at come from defaults
INSERT INTO customer_events (event_id, customer_id) VALUES (1, 10);

-- fails: check constraint, 'delete' is not an allowed type
-- INSERT INTO customer_events (event_id, customer_id, event_type) VALUES (2, 10, 'delete');

SELECT * FROM customer_events;