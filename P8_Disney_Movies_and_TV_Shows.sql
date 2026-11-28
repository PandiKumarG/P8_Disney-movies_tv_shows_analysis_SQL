/*
Q1. Identifying Above-Average Content Release Years
Business Requirement:

Identify the release years in which the number of titles released is greater than the average yearly title count calculated across all distinct release years in the dataset.

Calculation Requirements:
1. Calculate the total number of titles released for each year.
2. Calculate the average of these yearly title counts across all distinct release years in the dataset.
3. Identify the years whose individual title counts exceed this overall average.
Expected Output Columns:
- release_year
- total_titles
Intermediate Concept: Subquery.
*/

WITH year_wise_count_calc AS (
    SELECT 
        CAST(release_year AS NUMERIC) AS release_year,
        COUNT(title) AS release_count
    FROM "project_8_Disney_movies_and_tv_shows"
    GROUP BY CAST(release_year AS NUMERIC)
    HAVING COUNT(title) > (
        SELECT 
            CAST(COUNT(title) AS NUMERIC) / CAST( COUNT(DISTINCT release_year) AS NUMERIC) AS avg_yearly_release
        FROM "project_8_Disney_movies_and_tv_shows"
    )
)

SELECT
    release_year,
    release_count
FROM year_wise_count_calc
ORDER BY release_year

/*
Q2. Content Distribution by Audience Category
Business Requirement: Analyze the distribution of Disney+ titles across audience suitability categories by matching each title's rating with a supplementary rating-mapping table.

Calculation requirements:
1. Use a JOIN to match the dataset's rating column with the supplementary table's rating column.
2. Group the matched titles by audience_category and type (Movie or TV Show).
3. Count the number of titles in each combination.
Expected output columns:
- audience_category
- type
- total_titles
Intermediate concept: JOIN operations
Supplementary table
Create the following table in PostgreSQL:

Table name: rating_category_mapping_temp
Column	Data type
rating	VARCHAR(20)
audience_category	VARCHAR(50)

Sample records:
rating	audience_category
G	General Audience
TV-G	General Audience
TV-Y	General Audience
TV-Y7	General Audience
PG	Parental Guidance
TV-PG	Parental Guidance
PG-13	Teen Audience
TV-14	Teen Audience
R	Mature Audience
TV-MA	Mature Audience
NR	Not Rated

These are illustrative business groupings, not official rating classifications.

Important conditions:
- Use an INNER JOIN.
- Include only titles whose ratings match a record in the supplementary table.
- Count titles separately for Movies and TV Shows within each audience category.
- Sort by audience_category, then type.
*/

CREATE TABLE rating_category_mapping_temp (
    rating VARCHAR(20) NOT NULL,
    audience_category VARCHAR(50) NOT NULL
)

SELECT * FROM rating_category_mapping_temp

INSERT INTO rating_category_mapping_temp (rating , audience_category)
VALUES 
('G', 'General Audience'),
('TV-G', 'General Audience'),
('TV-Y', 'General Audience'),
('TV-Y7', 'General Audience'),
('PG', 'Parental Guidance'),
('TV-PG', 'Parental Guidance'),
('PG-13', 'Teen Audience'),
('TV-14', 'Teen Audience'),
('R', 'Mature Audience'),
('TV-MA', 'Mature Audience'),
('NR', 'Not Rated')

SELECT * FROM rating_category_mapping_temp

WITH joining_tables AS (
    SELECT
        supp_tab.audience_category AS audience_category,
        main_tab.type AS type,
        main_tab.title AS title
    FROM "project_8_Disney_movies_and_tv_shows" AS main_tab
    INNER JOIN rating_category_mapping_temp AS supp_tab
        ON main_tab.rating = supp_tab.rating
),

grouping_by AS (
    SELECT
        cte_1.audience_category,
        cte_1.type,
        COUNT(cte_1.title) AS total_count
    FROM joining_tables AS cte_1
    GROUP BY cte_1.audience_category, cte_1.type
)

SELECT
    cte_2.audience_category,
    cte_2.type,
    cte_2.total_count
FROM grouping_by AS cte_2
ORDER BY cte_2.audience_category ASC, cte_2.type ASC

/*
Q3. Ranking Content Ratings by Content Type
Business Requirement: Disney+ wants to identify its most frequently used audience ratings and compare their distribution between Movies and TV Shows.

Calculation requirements:
1. Calculate the total number of titles for each rating, separately for Movies and TV Shows.
2. Exclude records where rating is NULL.
3. Rank the ratings separately within Movies and TV Shows, based on total_titles in descending order.
4. Use DENSE_RANK() so that ratings with equal title counts receive the same rank, without skipping the next rank.
5. Include all ratings in the final output.
Expected output columns:
- type
- rating
- total_titles
- rating_rank
Intermediate concept: Window Functions (DENSE_RANK, PARTITION BY)
*/

WITH grouping_title AS (
    SELECT
        "type",
        rating,
        COUNT(title) AS title_count
    FROM "project_8_Disney_movies_and_tv_shows"
    WHERE rating IS NOT NULL
    GROUP BY "type", rating
),

rating_rank_calc AS (
    SELECT
        "type",
        rating,
        title_count,
        DENSE_RANK() OVER (
            PARTITION BY "type"
            ORDER BY title_count DESC
        ) AS rating_rank
    FROM grouping_title  
)

SELECT 
    "type",
    rating,
    title_count,
    rating_rank
FROM rating_rank_calc
ORDER BY "type" ASC, rating_rank ASC

/*
Q4. Monthly Content Addition Trends: Movies vs. TV Shows
Business Requirement: Disney+ wants to compare how Movies and TV Shows were added to the platform over time and identify monthly differences in content additions.

Calculation requirements:
1. Consider records with a non-NULL date_added.
2. Convert date_added into a date using the format DD-Mon-YY.
3. Extract the year and month from the converted date.
4. Separately retrieve monthly addition counts for Movies and TV Shows.
5. Combine these two result sets using UNION ALL.
6. Use conditional aggregation to display the Movie and TV Show counts side by side for each year-month combination.
Expected output columns:
- year
- month
- movie_additions
- tv_show_additions
*/

WITH filtered_data AS (
    SELECT
        EXTRACT(YEAR FROM TO_DATE(date_added, 'DD-Mon-YY')) AS "Year",
        EXTRACT(MONTH FROM TO_DATE(date_added, 'DD-Mon-YY')) AS "Month",
        type
    FROM "project_8_Disney_movies_and_tv_shows" AS tab_1
    WHERE tab_1.date_added IS NOT NULL AND tab_1.type = 'Movie'

    UNION ALL

    SELECT
        EXTRACT(YEAR FROM TO_DATE(date_added, 'DD-Mon-YY')) AS "Year",
        EXTRACT(MONTH FROM TO_DATE(date_added, 'DD-Mon-YY')) AS "Month",
        type
    FROM "project_8_Disney_movies_and_tv_shows" AS tab_2
    WHERE tab_2.date_added IS NOT NULL AND tab_2.type = 'TV Show'
)

SELECT
    "Year",
    "Month",
    COUNT(*) AS total_count,
    COUNT(
        CASE 
            WHEN "type" = 'Movie' THEN 1
        END
    ) AS movie_additions,
    COUNT(
        CASE
            WHEN "type" = 'TV Show' THEN 1
        END
    ) AS tv_show_additions
FROM filtered_data
GROUP BY "Year", "Month" 
ORDER BY "Year" ASC, "Month" ASC


