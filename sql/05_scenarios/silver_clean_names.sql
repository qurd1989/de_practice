-- silver cleaning rule for customer names: trim, lowercase, fake blanks to NULL
SELECT raw_id,
       NULLIF(NULLIF(LOWER(TRIM(name)), 'n/a'), '') AS clean_name
FROM raw_customers
ORDER BY raw_id;

-- data quality counts: COUNT(*) counts rows, COUNT(column) skips NULLs
SELECT COUNT(*) AS total_rows,
       COUNT(NULLIF(NULLIF(LOWER(TRIM(name)), 'n/a'), '')) AS valid_names,
       COUNT(*) - COUNT(NULLIF(NULLIF(LOWER(TRIM(name)), 'n/a'), '')) AS missing_names
FROM raw_customers;