-- clean_status: turn null and empty status into 'unknown', two ways

DROP TABLE IF EXISTS status_samples;

CREATE TABLE status_samples (
    order_id INTEGER PRIMARY KEY,
    status   TEXT
);

-- good value, null, empty string, good value
INSERT INTO status_samples (order_id, status) VALUES
    (1, 'new'),
    (2, NULL),
    (3, ''),
    (4, 'shipped');

-- version 1: case, is null needed because = null is never true
SELECT order_id,
       status,
       CASE
           WHEN status IS NULL THEN 'unknown'
           WHEN status = '' THEN 'unknown'
           ELSE status
       END AS clean_status
FROM status_samples
ORDER BY order_id;

-- version 2: nullif turns '' into null, coalesce fills every null
SELECT order_id,
       status,
       COALESCE(NULLIF(status, ''), 'unknown') AS clean_status
FROM status_samples
ORDER BY order_id;