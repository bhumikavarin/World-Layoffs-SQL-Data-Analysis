-- WORLD LAYOFFS DATA CLEANING

-- Steps involved in data cleaning:
-- 1. Remove duplicate records
-- 2. Standardize the data
-- 3. Handle NULL and blank values
-- 4. Remove unnecessary columns


-- Create a staging table as a copy of the original layoffs table
CREATE TABLE layoffs_staging_5
AS SELECT *
FROM layoffs;

-- View the copied data
SELECT *
FROM layoffs_staging_5;


-- STEP 1: REMOVE DUPLICATES

-- Use ROW_NUMBER() to identify duplicate records.
-- PARTITION BY groups records having identical values across the selected columns.
-- ROW_NUMBER() assigns a unique number to each record within a group.
-- Records with row_num > 1 are duplicates.

WITH duplicate_cte AS
(
    SELECT *,
    ROW_NUMBER() OVER(
        PARTITION BY company, location, total_laid_off,
        percentage_laid_off, `date`, stage, country,
        funds_raised_millions
    ) AS row_num
    FROM layoffs_staging_5
)
SELECT *
FROM duplicate_cte
WHERE row_num > 1;


-- Create another staging table with an additional row_num column
-- to identify duplicate records for deletion.

CREATE TABLE layoffs_staging5
SELECT *,
ROW_NUMBER() OVER(
    PARTITION BY company, location, total_laid_off,
    percentage_laid_off, `date`, stage, country,
    funds_raised_millions
) AS row_num
FROM layoffs_staging_5;

-- Delete duplicate records where row_num is greater than 1
DELETE
FROM layoffs_staging5
WHERE row_num > 1;


-- STEP 2: STANDARDIZE DATA

-- Remove leading and trailing spaces from company names
UPDATE layoffs_staging5
SET company = TRIM(company);

-- Check distinct country values and remove trailing dots if required
-- SELECT DISTINCT country, TRIM(TRAILING '.' FROM country)
-- FROM layoffs_staging5
-- +ORDER BY 1;

-- Remove trailing dots from country names
UPDATE layoffs_staging5
SET country = TRIM(TRAILING '.' FROM country);

-- Check industry values beginning with 'Crypto'
-- SELECT DISTINCT industry
-- FROM layoffs_staging5
-- WHERE industry LIKE 'Crypto%';

-- Standardize all industry names beginning with 'Crypto'
-- by replacing them with a common value 'Crypto'
UPDATE layoffs_staging5
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%';

-- Convert date values from string format into proper DATE format
-- STR_TO_DATE() converts the given string into a date
UPDATE layoffs_staging5
SET `date` = STR_TO_DATE(`date`, '%m/%d/%Y');


-- STEP 3: HANDLE NULL AND BLANK VALUES

-- View the data to identify NULL and blank values
SELECT *
FROM layoffs_staging5
;

-- Delete records where both total_laid_off and percentage_laid_off
-- are NULL, as they do not provide layoff information
DELETE
FROM layoffs_staging5
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

-- Convert blank industry values into NULL
-- so that missing values can be handled consistently
UPDATE layoffs_staging5
SET industry = NULL
WHERE industry = '';

-- Populate missing industry values using another record
-- belonging to the same company and location.
-- Self-join the table to match records with the same company and location.
-- Update t1.industry using the non-NULL industry value from t2.

UPDATE
-- SET t1.industry = t2.industry
-- SELECT t1.industry, t2.industry
layoffs_staging5 AS t1
JOIN layoffs_staging5 AS t2
     ON t1.company = t2.company
     AND t1.location = t2.location
SET t1.industry = t2.industry
WHERE t1.industry IS NULL
AND t2.industry IS NOT NULL;


-- View the cleaned dataset
SELECT *
FROM layoffs_staging5;


-- STEP 4: REMOVE UNNECESSARY COLUMN

-- Remove the temporary row_num column used for duplicate identification
ALTER TABLE layoffs_staging5
DROP COLUMN row_num;

-- EXPLORATORY DATA ANALYSIS (EDA)

-- Find the maximum and minimum number of employees laid off
SELECT MAX(total_laid_off), MIN(total_laid_off)
FROM layoffs_staging5;

-- Identify companies where 100% of employees were laid off
-- percentage_laid_off = 1 represents 100%
SELECT company, percentage_laid_off
FROM layoffs_staging5
WHERE percentage_laid_off = 1;

-- View the complete cleaned dataset
SELECT *
FROM layoffs_staging5;

-- List companies according to the total number of employees laid off
-- ORDER BY 2 DESC sorts using the second selected column in descending order
SELECT company, total_laid_off
FROM layoffs_staging5
ORDER BY 2 DESC;

-- Calculate total layoffs for each country
-- GROUP BY groups records country-wise
SELECT country, SUM(total_laid_off)
FROM layoffs_staging5
GROUP BY country
ORDER BY 2 DESC;

-- Calculate total layoffs for each company
SELECT company, SUM(total_laid_off)
FROM layoffs_staging5
GROUP BY company
ORDER BY 2 DESC;

-- Calculate total layoffs for each industry
SELECT industry, SUM(total_laid_off)
FROM layoffs_staging5
GROUP BY industry
ORDER BY 2 DESC;

-- Analyze monthly layoffs for each company
-- SUBSTRING(date, 1, 7) extracts the year and month (YYYY-MM)
SELECT company, SUBSTRING(`date`, 1, 7), SUM(total_laid_off)
FROM layoffs_staging5
GROUP BY company, SUBSTRING(`date`, 1, 7)
ORDER BY 1;

-- Calculate yearly layoffs for each company
-- YEAR() extracts the year from the date
SELECT company, YEAR(`date`) AS years, SUM(total_laid_off)
FROM layoffs_staging5
GROUP BY company, YEAR(`date`)
ORDER BY 3 DESC;


-- Find the top 5 companies with the highest layoffs in each year
-- First CTE: Calculate yearly layoffs for each company
-- Second CTE: Apply DENSE_RANK() to rank companies within each year
-- PARTITION BY years creates separate ranking groups for each year
-- DENSE_RANK() assigns the same rank to tied values without skipping ranks
-- Final query selects companies ranked in the top 5

WITH company_laid_off(company, years, total_laid_off) AS
(
    SELECT company, YEAR(`date`) AS years, SUM(total_laid_off)
    FROM layoffs_staging5
    GROUP BY company, YEAR(`date`)
),
company_total AS
(
    SELECT *,
    DENSE_RANK() OVER(
        PARTITION BY years
        ORDER BY total_laid_off DESC
    ) AS ranking
    FROM company_laid_off
    WHERE years IS NOT NULL
)
SELECT *
FROM company_total
WHERE ranking <= 5;


-- View the complete dataset again
SELECT *
FROM layoffs_staging5;

-- Calculate total layoffs for each year
-- Exclude records where the date is NULL
SELECT YEAR(`date`) AS years, SUM(total_laid_off)
FROM layoffs_staging5
WHERE YEAR(`date`) IS NOT NULL
GROUP BY YEAR(`date`)
ORDER BY years
;

-- Calculate total layoffs for each funding stage
SELECT stage, SUM(total_laid_off)
FROM layoffs_staging5
GROUP BY stage
ORDER BY 2 DESC;

-- Calculate the sum of layoff percentages for each company
SELECT company, SUM(percentage_laid_off)
FROM layoffs_staging5
GROUP BY company
ORDER BY 2 DESC;

-- Analyze the sum of layoff percentages for each company year-wise
SELECT company, YEAR(`date`), SUM(percentage_laid_off)
FROM layoffs_staging5
GROUP BY company, YEAR(`date`)
ORDER BY 3 DESC;


-- Calculate the yearly rolling total of employees laid off
-- First CTE: Calculate total layoffs for each year
-- Second query: Use a window function to calculate cumulative layoffs
-- OVER(ORDER BY years) creates a running total in chronological order

WITH rolling_total(years, total_laid_off) AS
(
    SELECT YEAR(`date`) AS years, SUM(total_laid_off)
    FROM layoffs_staging5
    GROUP BY YEAR(`date`)
)

SELECT *,
SUM(total_laid_off) OVER(ORDER BY years) AS rolling_sum
FROM rolling_total
WHERE years IS NOT NULL
;


-- Find the top 5 industries with the highest total layoffs
-- First calculate total layoffs for each industry
-- ROW_NUMBER() assigns a unique rank based on total layoffs
-- Final query selects the first five industries

WITH industry_layoff AS
(
    SELECT industry,
    SUM(total_laid_off) AS total_layoff,
    ROW_NUMBER() OVER(
        ORDER BY SUM(total_laid_off) DESC
    ) AS ranking
    FROM layoffs_staging5
    GROUP BY industry
)

SELECT *
FROM industry_layoff
WHERE ranking <= 5;