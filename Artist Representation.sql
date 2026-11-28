-- Artist Representation--
-- Total number of artworks that went to museum/Total number of artworks created 
SELECT 
    COUNT(DISTINCT work_id) AS total_works,
    COUNT(DISTINCT CASE WHEN museum_id IS NOT NULL THEN work_id END) AS works_in_museum,
    ROUND((COUNT(DISTINCT CASE WHEN museum_id IS NOT NULL THEN work_id END) * 100.0)/ NULLIF(COUNT(DISTINCT work_id), 0), 2) AS museum_share_pct
FROM work;




-- Top 5 countries with artworks in its museums
SELECT 
    m.country, COUNT(w.work_id) AS worksbycountry
FROM work w 
    JOIN museum m 
		ON w.museum_id = m.museum_id
GROUP BY m.country
ORDER BY worksbycountry DESC
Limit 5;



-- Which artists have the most artworks in the dataset?
SELECT
    a.artist_id,
    a.full_name,
    COUNT(DISTINCT w.work_id) AS artwork_count
FROM work AS w
JOIN artist AS a 
	ON a.artist_id = w.artist_id
GROUP BY a.artist_id, a.full_name
ORDER BY artwork_count DESC, a.artist_id
LIMIT 10;


-- Which artists are represented across the most museums and countries?
SELECT 
    w.artist_id,
    a.full_name,
    COUNT(distinct w.work_id) AS total_works,
    COUNT(DISTINCT m.museum_id) AS total_linked_museums,
    COUNT(DISTINCT m.country) AS total_countries
FROM
    work AS w
        JOIN artist AS a 
			ON w.artist_id = a.artist_id
        LEFT JOIN museum AS m 
			ON w.museum_id = m.museum_id
GROUP BY w.artist_id , a.full_name
ORDER BY total_linked_museums DESC , total_countries DESC;


-- What share of each artist’s museum-linked works is at their leading museum?
WITH works_calc AS (
    SELECT
        artist_id,
        museum_id,
        COUNT(DISTINCT CASE WHEN museum_id IS NOT NULL THEN work_id END) AS works_per_museum
    FROM work
    GROUP BY artist_id, museum_id
),
museum_ranking AS (
    SELECT
        artist_id,
        museum_id,
        works_per_museum,
        SUM(works_per_museum) OVER (PARTITION BY artist_id) AS total_work_in_museum,
        RANK() OVER (PARTITION BY artist_id ORDER BY works_per_museum DESC) AS ranking
    FROM works_calc
)
SELECT
    a.artist_id,
    a.full_name,
    m.name AS leading_museum,
    mr.total_work_in_museum,
    mr.works_per_museum AS work_in_leading_museum,
    ROUND((100.0 * mr.works_per_museum) / mr.total_work_in_museum, 2) AS leading_museum_share_pct
FROM museum_ranking AS mr
JOIN artist AS a
    ON mr.artist_id = a.artist_id
JOIN museum AS m
    ON mr.museum_id = m.museum_id
WHERE mr.ranking = 1
ORDER BY mr.total_work_in_museum DESC;

  
  


