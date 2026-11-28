-- Artwork Pricing Analysis --


-- Which price band do most listed sale prices fall?
WITH clean_prices AS (
    SELECT DISTINCT work_id, size_id, sale_price, regular_price
    FROM product_size
),
price_bands AS (
    SELECT
        sale_price,
        CASE
            WHEN sale_price < 250 THEN 'Under 250'
            WHEN sale_price < 500 THEN '250 to under 500'
            WHEN sale_price < 750 THEN '500 to under 750'
            ELSE '750 and above'
        END AS price_band
    FROM clean_prices)
    
SELECT
    price_band,
    COUNT(*) AS listing_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS listing_share_pct,
    MIN(sale_price) AS lowest_price,
    MAX(sale_price) AS highest_price
FROM price_bands
GROUP BY price_band
ORDER BY lowest_price;



-- what are the top canvas size choices for artwork?
 SELECT
        p.size_id,
        w.artist_id,
        COUNT(DISTINCT p.work_id) AS artwork_count
    FROM product_size AS p
    JOIN work AS w ON w.work_id = p.work_id
    WHERE p.sale_price > 0
    GROUP BY p.size_id, w.artist_id
    order by artwork_count DESC;



-- Which artists have the highest average listed price at the same canvas size?
WITH size_prices AS (
    SELECT DISTINCT w.artist_id, p.work_id, p.sale_price
    FROM product_size AS p
    JOIN work AS w 
		ON w.work_id = p.work_id
    WHERE p.size_id = '3040') 	-- compared artists’ average listed sale prices at 30 × 40 inches as it is one of the most widely used canvas sizes in the dataset
SELECT
    a.full_name,
    COUNT(*) AS artwork_count,
    ROUND(AVG(p.sale_price), 2) AS avg_sale_price
FROM size_prices AS p
JOIN artist AS a 
	ON a.artist_id = p.artist_id
GROUP BY a.artist_id, a.full_name
HAVING COUNT(*) >= 10            -- The 10-artwork minimum filter keeps an artist’s average listed price from being driven by just one or two artworks
ORDER BY avg_sale_price DESC
LIMIT 10;


-- How much more does the larger canvas cost for the same artwork? 
WITH size_prices AS (
    SELECT DISTINCT work_id, size_id, sale_price
    FROM product_size
)
SELECT
    ROUND(100.0 * (large.sale_price - small.sale_price) / small.sale_price, 2) AS price_increase_pct, 
    COUNT(*) AS artwork_count
FROM size_prices AS small
JOIN size_prices AS large ON large.work_id = small.work_id
WHERE small.size_id = '3040'   -- (comparing Match the 30 × 40 and 36 × 48 inch listings) 
  AND large.size_id = '3648'
GROUP BY price_increase_pct
ORDER BY artwork_count DESC, price_increase_pct;


-- Which listings have discounts above 50%?
-- (the artwork, artist, canvas size, and recorded museum for each listing priced below half of its listed regular price)
SELECT DISTINCT
    p.work_id,
    w.name AS artwork,
    a.full_name AS artist,
    m.name AS recorded_museum,
    p.size_id,
    p.sale_price,
    p.regular_price,
    ROUND(100.0 * (p.regular_price - p.sale_price) / p.regular_price, 2)
        AS discount_percent
FROM product_size AS p
JOIN work AS w ON w.work_id = p.work_id
JOIN artist AS a ON a.artist_id = w.artist_id
LEFT JOIN museum AS m ON m.museum_id = w.museum_id
WHERE p.sale_price > 0
  AND p.regular_price > 0
  AND p.sale_price < p.regular_price / 2
ORDER BY discount_percent DESC, p.work_id, p.size_id;
