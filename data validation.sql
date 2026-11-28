-- Count exact duplicate rows

WITH table_counts AS (
    SELECT 'work' AS table_name,
           (SELECT COUNT(*) FROM work) AS raw_rows,
           (SELECT COUNT(*) FROM (SELECT DISTINCT * FROM work) AS d) AS distinct_rows
    UNION ALL
    SELECT 'artist',
           (SELECT COUNT(*) FROM artist),
           (SELECT COUNT(*) FROM (SELECT DISTINCT * FROM artist) AS d)
    UNION ALL
    SELECT 'museum',
           (SELECT COUNT(*) FROM museum),
           (SELECT COUNT(*) FROM (SELECT DISTINCT * FROM museum) AS d)
    UNION ALL
    SELECT 'product_size',
           (SELECT COUNT(*) FROM product_size),
           (SELECT COUNT(*) FROM (SELECT DISTINCT * FROM product_size) AS d)
    UNION ALL
    SELECT 'canvas_size',
           (SELECT COUNT(*) FROM canvas_size),
           (SELECT COUNT(*) FROM (SELECT DISTINCT * FROM canvas_size) AS d)
)
SELECT
    table_name,
    raw_rows,
    distinct_rows,
    raw_rows - distinct_rows AS duplicate_extras
FROM table_counts;


-- Validate museum geography
SELECT DISTINCT country
FROM museum;

SELECT count(DISTINCT country)
FROM museum;

-- Standardize both labels to United Kingdom 
UPDATE museum
SET country = 'United Kingdom'
WHERE LOWER(TRIM(country)) IN ('uk', 'united kingdom');

SELECT count(DISTINCT country)
FROM museum;


WITH clean_prices AS (
    SELECT DISTINCT work_id, size_id, sale_price, regular_price
    FROM product_size
)
SELECT
    (SELECT COUNT(*) FROM product_size) AS raw_rows,
    COUNT(*) AS distinct_listings,
    (SELECT COUNT(*) FROM product_size) - COUNT(*) AS duplicate_rows,
    COUNT(DISTINCT work_id) AS priced_artworks,
    COUNT(CASE
        WHEN sale_price IS NULL OR regular_price IS NULL
          OR sale_price <= 0 OR regular_price <= 0 THEN 1
    END) AS invalid
FROM clean_prices;

