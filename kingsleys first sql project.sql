CREATE TABLE layoffs_staging
LIKE layoffs;

INSERT layoffs_staging
SELECT*
FROM layoffs;

--- to view new table created, 

SELECT*
FROM layoffs_staging;


-- STEP 2: REMOVE DUPLICATE ROWS
-- We can identify duplicates using a window function like ROW_NUMBER().

-- First, let's identify the duplicates by partitioning over columns that should uniquely identify a row.
SELECT *,
ROW_NUMBER() OVER (
    PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions
) AS row_num
FROM layoffs_staging;

-- Now, use a CTE (Common Table Expression) to delete the duplicate rows where row_num > 1.
-- NOTE: MySQL does not allow you to delete directly from a CTE that you are selecting from in the same statement. A common workaround is to create another CTE or a temporary table.

-- Deleting duplicates (Works on SQL Server, PostgreSQL)
WITH duplicate_cte AS (
    SELECT *,
    ROW_NUMBER() OVER (
        PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions
    ) AS row_num
    FROM layoffs_staging
)
DELETE
FROM duplicate_cte
WHERE row_num > 1;

-- Deleting duplicates (Alternative for MySQL)
CREATE TABLE layoffs_staging2
AS
SELECT *
FROM (
    SELECT *,
    ROW_NUMBER() OVER (
        PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions
    ) AS row_num2
    FROM layoffs_staging
) AS temp_table
WHERE row_num = 1;

-- Now you can drop the old staging table and rename the new one.
DROP TABLE layoffs_staging;
ALTER TABLE layoffs_staging2 RENAME TO layoffs_staging;

-- Check to ensure duplicates are gone. The following query should return no results.
SELECT *
FROM (
    SELECT *,
    ROW_NUMBER() OVER (
        PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions
    ) AS row_num1
    FROM layoffs_staging
) AS temp_table
WHERE row_num1 > 1;

SELECT*
FROM layoffs_staging;  # to view table

-- STEP 3: STANDARDIZE DATA
-- Clean up inconsistencies, such as extra spaces or variations in names.

-- Trim whitespace from text columns
SELECT*
FROM layoffs_staging;

UPDATE layoffs_staging
SET company = TRIM(company),
    location = TRIM(location),
    industry = TRIM(industry),
    country = TRIM(country);

-- Example: Standardize company names (e.g., if 'Crypto.com' also appears as 'Crypto')
UPDATE layoffs_staging
SET company = 'Crypto.com'
WHERE company LIKE 'Crypto%';

select distinct industry
from layoffs_staging
order by 1;


SELECT DISTINCT company
from layoffs_staging
order by 1;

SELECT *
from layoffs_staging
where industry like "cypto%";

SELECT DISTINCT location
from layoffs_staging
order by 1;   #looks ok


SELECT DISTINCT country
from layoffs_staging
order by 1;

  

-- Example: Standardize country names (e.g., if 'United States.' appears with a period)
UPDATE layoffs_staging
SET country = 'United States'
WHERE country LIKE 'United States%';

#to change the date format
 select `date`,
 STR_TO_DATE(`date`, '%m/%d/%Y' )
 from layoffs_staging;
 
 
			#OR
            
            
 -- STEP 5: CORRECT DATA TYPES
-- Often, dates are imported as text. Let's convert the `date` column.

-- The exact function varies by SQL dialect.
-- For MySQL:
ALTER TABLE layoffs_staging
MODIFY COLUMN `date` DATE;   #(DO THIS AFTER)

UPDATE layoffs_staging
SET `date` = STR_TO_DATE(`date`, '%m/%d/%Y'); -- Adjust the format '%m/%d/%Y' to match your data (DO THIS FIRST)

SELECT *
from layoffs_staging
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

SELECT*
from layoffs_staging
where industry is null
or industry = '';  # '' means blank

SELECT*
from layoffs_staging
where company = "Airbnb";


 -- Now, populate NULL values where appropriate.
-- For `industry`, if we find a company with a NULL industry but it has a non-NULL industry on another row, we can populate it.
UPDATE layoffs_staging t1
JOIN layoffs_staging t2 ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE t1.industry IS NULL AND t2.industry IS NOT NULL;

-- First, it's often useful to turn empty strings ('') into NULLs for easier filtering.
UPDATE layoffs_staging
SET industry = NULL
WHERE industry = '';


select* 
from layoffs_staging;


-- Calculate the average first
SET @avg_laid_off = (SELECT AVG(total_laid_off) FROM layoffs_staging WHERE total_laid_off IS NOT NULL);


-- For numerical columns, you could replace NULL with 0 or an average.
-- Replacing `total_laid_off` NULLs with the average of the column.
-- Note: A "row average" is not a standard concept in SQL as rows contain mixed data types.
-- The standard practice is to use the average of the specific COLUMN.
-- Update the table
UPDATE layoffs_staging
SET total_laid_off = @avg_laid_off
WHERE total_laid_off IS NULL;


-- EXPLORATORY DATA ANALYSIS (EDA)

SELECT*
FROM layoffs_staging;

SELECT company, sum(total_laid_off)
FROM layoffs_staging
group by company
order by 2 desc;


SELECT country, sum(total_laid_off)
FROM layoffs_staging
group by country
order by 2 desc;


SELECT year(`date`), sum(total_laid_off)
FROM layoffs_staging
group by  year(`date`)
order by 2 desc;


SELECT stage, sum(total_laid_off)
FROM layoffs_staging
group by  stage
order by 2 desc;



SELECT substring(`date`,1,7) as `MONTH`, sum(total_laid_off)
FROM layoffs_staging
where substring(`date`,1,7) is not null
group by  `MONTH`
order by 1 asc;


WITH Rolling_total as 
(
SELECT substring(`date`,1,7) as `MONTH`, sum(total_laid_off) as total_off 
FROM layoffs_staging
where substring(`date`,1,7) is not null
group by  `MONTH`
order by 1 asc)
select `MONTH`, total_off,
 sum(total_off) over (order by `MONTH` ) as rolling_total
from Rolling_total;




SELECT company, YEAR(`date`), sum(total_laid_off)
FROM layoffs_staging
where substring(`date`,1,7) is not null
group by company, YEAR(`date`)
order by 2 desc;


SELECT company,  YEAR(`date`), sum(total_laid_off)
FROM layoffs_staging
group by company, YEAR(`date`)
order by 3 desc;


with company_year (company, years, total_laid_off) as
(
SELECT company,  YEAR(`date`), sum(total_laid_off)
FROM layoffs_staging
group by company, YEAR(`date`)
), company_year_rank as
(
select*, 
dense_rank() over(partition by years order by total_laid_off desc) as ranking
from company_year
where years is not null)
select*
from  company_year_rank
where ranking <=5;



ALTER TABLE layoffs_staging
DROP COLUMN row_num ; -- Use the name of your excess column

ALTER TABLE layoffs_staging
DROP COLUMN row_num2 ; -- Use the name of your excess column

SELECT funds_raised_millions
FROM layoffs_staging
WHERE funds_raised_millions IS NULL;


SELECT*
FROM layoffs_staging;


-- Calculate the average first
SET @avg_funds_raised_millions = (SELECT AVG(funds_raised_millions) FROM layoffs_staging WHERE funds_raised_millions IS NOT NULL);


UPDATE layoffs_staging
SET funds_raised_millions = @avg_funds_raised_millions
WHERE funds_raised_millions IS NULL;

SELECT*
FROM layoffs_staging;


SELECT *
FROM layoffs_staging
where industry = "crypto"
and total_laid_off = 90 ;