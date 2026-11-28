# Project 8 – Disney+ Movies and TV Shows Analysis Using SQL

## Project Overview
This project analyzes Disney+ Movies and TV Shows using PostgreSQL. It explores content release trends, audience rating distributions, rating popularity across content types, and monthly content additions to the platform.

## Dataset Overview
- **Dataset:** Disney+ Movies and TV Shows
- **Records:** 1,450
- **Columns:** 12
- **Database:** PostgreSQL
- **Main Table:** `project_8_disney_movies_and_tv_shows`

## Business Analysis

### Q1. Identifying Above-Average Content Release Years
Identified release years in which the number of titles exceeded the average yearly title count calculated across all distinct release years in the dataset.

**SQL Concepts:** Subqueries, CTEs, GROUP BY, HAVING, aggregate functions.

### Q2. Content Distribution by Audience Category
Analyzed the distribution of Movies and TV Shows across audience suitability categories using a supplementary rating-mapping table.

**SQL Concepts:** INNER JOIN, CTEs, GROUP BY, aggregate functions.

### Q3. Ranking Content Ratings by Content Type
Identified and ranked the most frequently assigned audience ratings separately for Movies and TV Shows.

**SQL Concepts:** Window Functions, DENSE_RANK(), PARTITION BY, CTEs.

### Q4. Monthly Content Addition Trends: Movies vs. TV Shows
Compared monthly additions of Movies and TV Shows to the Disney+ platform over time.

**SQL Concepts:** UNION ALL, TO_DATE(), EXTRACT(), CTEs, conditional aggregation, CASE WHEN.

## Tools and Technologies
- PostgreSQL
- SQL

## Project Objective
To apply SQL fundamentals and intermediate concepts to practical content-analysis scenarios, derive meaningful insights, and strengthen SQL query development and analytical problem-solving skills.