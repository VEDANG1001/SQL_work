-- netflix project
DROP TABLE IF EXISTS netflix;
CREATE TABLE netflix
(
 show_id VARCHAR(10),	
 type    VARCHAR(10),
 title   VARCHAR(150),
 director VARCHAR(250),
 castS     VARCHAR(1000),
 country  VARCHAR(200),
 date_added VARCHAR(100),
 release_year INTEGER,
 rating     VARCHAR(10),
 duration   VARCHAR(20),
 listed_in  VARCHAR(300),
 description VARCHAR(500)
); 

SELECT * FROM netflix;

SELECT 
count(*)as total_content
FROM netflix;

SELECT 
DISTINCT type
FROM netflix;

SELECT 
DISTINCT country
FROM netflix;

-- 1. count the number of movies vs tv shows

SELECT type,
count(*)
FROM netflix
group by type;

-- 2.find the most comman rating for movies and tv shows
SELECT 
type,
rating
FROM
( 
 SELECT type, rating, COUNT(rating) as rate,
  RANK() OVER (PARTITION BY type ORDER BY COUNT(rating)) AS ranking 
  FROM netflix
  GROUP BY type, rating 
  ORDER BY rate,type
) 
 as t1
 where ranking =18;



 -- LIST ALLMOVIES RELESED IN A SPECIFIC YEARA(2020)

 SELECT * FROM netflix
 WHERE TYPE = 'Movie'
 AND release_year = 2020;

-- FIND THE TOP 5 COUNTRIES WITH THE MOST CONTENT ON NETFLIX


 SELECT unnest(string_to_array(country, ',')) as new_country, 
 count(show_id) as shows
 FROM netflix
 group by new_country
 order by shows desc limit 5;

 -- identify longest movie


SELECT * FROM netflix
where 
 type = 'Movie'
 and 
 duration = (select max(duration) from netflix);


 -- find content added in last 5 years
SELECT * FROM netflix
 where 
  to_date(date_added, 'month DD, YYYY') >= CURRENT_DATE - INTERVAL '5 YEARS'
 
 SELECT CURRENT_DATE - INTRVAL'5 YEARS'


-- find all the movies and tv shows directed by rajiv chilaka

SELECT * FROM netflix
WHERE director ILIKE '%Rajiv Chilaka%';


-- LIST ALL ALL TV SHOW WITH MORE THEN 5 SEASONS

SELECT * FROM netflix
 WHERE 
 type = 'TV Show'
 AND 
   split_part(duration, ' ',1 ):: numeric> 5 

-- count thee number of content items in each genre

SELECT 
     unnest(string_to_array(listed_in,',')) as genra,
	 count(show_id)
FROM netflix
group by genra;


-- find each year the average number of content release by india on netflix.
--return top 5 year with highest avg content release!


SELECT
 EXTRACT(YEAR FROM to_date(date_added, 'month DD,YYYY')) as year,
 count(*)
 from netflix
 where country = 'India'
 group by year

-- list of all movies that are documentries
SELECT * FROM netflix
WHERE listed_in ILIKE '%documentaries%';

-- find all content without a director

SELECT * FROM netflix
WHERE director IS null;

-- find how many movies actor 'salman khan' appearde in last 10 year
 select * from netflix 
 where 
 casts ILIKE '%salman khan%'
 and 
 release_year > extract(year from current_date) - 11;

 -- find the top 10 actors who have appeared in the highest nuber of movies prodused inindia
SELECT 
  actor,
  COUNT(*) AS total_time
FROM (
  SELECT unnest(string_to_array(casts, ',')) AS actor
  FROM netflix
  where country ILIKE '%India%'
) AS t
GROUP BY actor
ORDER BY total_time DESC;

/* CATEGORIZE THE CONTENT BASED ON THE PRESENCE OF THE KEYWORDS
'KILL' AND ' VIOLEANCE' IN THE DESCRIPTION FILED.LABEL CONTENT 
CONTAINING THESE KEYWORDS AS 'BED' AND ALL OTHER CONTENT  HOW MANY
ITEMS FALL INTO EACH CATEGOREY.*/

WITH new_table
as(

SELECT * ,
  CASE
  WHEN
  description ILIKE '%kill%'
  OR
  description ILIKE '%VIOLENCE%' THEN 'BAD CONTENT'
  ELSE 'GOOD CONTENT'
  END category 
FROM netflix 
)
select category,
count(*)as total_count
from new_table
group by 1;