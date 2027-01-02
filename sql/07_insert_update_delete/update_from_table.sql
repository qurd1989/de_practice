-- update from another table: apply new prices from a staging table

DROP TABLE IF EXISTS price_updates;
DROP TABLE IF EXISTS products;

CREATE TABLE products (
    product_id INTEGER PRIMARY KEY,
    name       TEXT NOT NULL,
    price      NUMERIC(10,2) NOT NULL
);

CREATE TABLE price_updates (
    product_id INTEGER PRIMARY KEY,
    new_price  NUMERIC(10,2) NOT NULL
);

INSERT INTO products VALUES (1, 'laptop', 1000.00), (2, 'phone', 600.00), (3, 'tablet', 400.00);

-- new prices for laptop and tablet only, the phone has none
INSERT INTO price_updates VALUES (1, 950.00), (3, 420.00);

-- preview: products that have a new price
SELECT p.product_id, p.name, p.price, u.new_price
FROM products p
JOIN price_updates u ON p.product_id = u.product_id;

-- update: set in the target, read from the source, expect update 2
UPDATE products p
SET price = u.new_price
FROM price_updates u
WHERE p.product_id = u.product_id;

-- verify: phone is untouched
SELECT * FROM products ORDER BY product_id;