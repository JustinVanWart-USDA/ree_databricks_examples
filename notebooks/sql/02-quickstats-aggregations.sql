-- ==============================================================================
-- 02 - Quick Stats Aggregations & Calculations
-- ==============================================================================
-- Purpose: Demonstrate aggregation and calculation techniques
-- Difficulty: 🟡 Intermediate
-- Database: nass_eastus_bd_databricks.quickstats.quickstats
-- ==============================================================================


-- ==============================================================================
-- Query 1: Average Yield Across Multiple States
-- ==============================================================================
-- Purpose: Compare average yields for a commodity across states
-- Description: Uses proper value cleaning and aggregation

SELECT
  `YEAR`,
  `STATE_NAME`,
  `STATISTICCAT_DESC`,
  `UNIT_DESC`,
  COUNT(*) as data_points,
  ROUND(AVG(CAST(REPLACE(`value`, ',', '') AS DECIMAL(10, 2))), 2) as avg_value,
  ROUND(MIN(CAST(REPLACE(`value`, ',', '') AS DECIMAL(10, 2))), 2) as min_value,
  ROUND(MAX(CAST(REPLACE(`value`, ',', '') AS DECIMAL(10, 2))), 2) as max_value
FROM
  `nass_eastus_bd_databricks`.`quickstats`.`quickstats`
WHERE
  `YEAR` BETWEEN 2021 AND 2023
  AND `GEO_LEVEL_DESC` = 'STATE'
  AND `STATE_NAME` IN ('ILLINOIS', 'INDIANA', 'IOWA', 'NEBRASKA')
  AND `COMMODITY_DESC` ILIKE '%corn%'
  AND `STATISTICCAT_DESC` ILIKE '%yield%'
  AND `value` NOT LIKE '%(%)%'
  AND `value` IS NOT NULL
GROUP BY
  `YEAR`,
  `STATE_NAME`,
  `STATISTICCAT_DESC`,
  `UNIT_DESC`
ORDER BY
  `YEAR` DESC,
  `STATE_NAME`;


-- ==============================================================================
-- Query 2: Top Counties by Production Volume
-- ==============================================================================
-- Purpose: Identify leading counties by production
-- Description: Demonstrates filtering, cleaning, and ranking operations

SELECT
  `YEAR`,
  `STATE_NAME`,
  `COUNTY_NAME`,
  `COMMODITY_DESC`,
  `STATISTICCAT_DESC`,
  `UNIT_DESC`,
  CAST(REPLACE(`value`, ',', '') AS BIGINT) as production_volume
FROM
  `nass_eastus_bd_databricks`.`quickstats`.`quickstats`
WHERE
  `YEAR` = 2023
  AND `GEO_LEVEL_DESC` = 'COUNTY'
  AND `STATE_NAME` IN ('CALIFORNIA', 'TEXAS')
  AND `COMMODITY_DESC` ILIKE '%cotton%'
  AND `STATISTICCAT_DESC` ILIKE '%production%'
  AND `value` NOT LIKE '%(%)%'
  AND `value` IS NOT NULL
ORDER BY
  production_volume DESC
LIMIT 20;


-- ==============================================================================
-- Query 3: Year-over-Year Change in Yield
-- ==============================================================================
-- Purpose: Calculate trends and changes in agricultural yields
-- Description: Window function to compare current year to previous year

WITH yield_data AS (
  SELECT
    `YEAR`,
    `STATE_NAME`,
    `COMMODITY_DESC`,
    `SHORT_DESC`,
    CAST(REPLACE(`value`, ',', '') AS DECIMAL(10, 2)) as yield_value
  FROM
    `nass_eastus_bd_databricks`.`quickstats`.`quickstats`
  WHERE
    `GEO_LEVEL_DESC` = 'STATE'
    AND `STATE_NAME` IN ('ILLINOIS', 'IOWA', 'NEBRASKA')
    AND `COMMODITY_DESC` ILIKE '%corn%'
    AND `STATISTICCAT_DESC` ILIKE '%yield%'
    AND `value` NOT LIKE '%(%)%'
    AND `value` IS NOT NULL
)
SELECT
  `YEAR`,
  `STATE_NAME`,
  `COMMODITY_DESC`,
  `SHORT_DESC`,
  yield_value,
  LAG(yield_value) OVER (PARTITION BY `STATE_NAME`, `COMMODITY_DESC` ORDER BY `YEAR`) as previous_year_yield,
  ROUND(
    (yield_value - LAG(yield_value) OVER (PARTITION BY `STATE_NAME`, `COMMODITY_DESC` ORDER BY `YEAR`))
    / LAG(yield_value) OVER (PARTITION BY `STATE_NAME`, `COMMODITY_DESC` ORDER BY `YEAR`) * 100,
    2
  ) as yoy_percent_change
FROM
  yield_data
ORDER BY
  `STATE_NAME`,
  `YEAR` DESC;


-- ==============================================================================
-- Query 4: Comparison of Multiple Statistics for a Single Commodity
-- ==============================================================================
-- Purpose: Create a pivot-like view of different statistics
-- Description: Demonstrates CASE WHEN for unpivoting data

SELECT
  `YEAR`,
  `STATE_NAME`,
  MAX(CASE WHEN `STATISTICCAT_DESC` ILIKE '%area%harvested%' 
       THEN CAST(REPLACE(`value`, ',', '') AS DECIMAL(12, 0)) END) as acres_harvested,
  MAX(CASE WHEN `STATISTICCAT_DESC` ILIKE '%yield%' 
       THEN CAST(REPLACE(`value`, ',', '') AS DECIMAL(10, 2)) END) as yield_per_acre,
  MAX(CASE WHEN `STATISTICCAT_DESC` ILIKE '%production%' 
       THEN CAST(REPLACE(`value`, ',', '') AS DECIMAL(15, 0)) END) as total_production
FROM
  `nass_eastus_bd_databricks`.`quickstats`.`quickstats`
WHERE
  `YEAR` BETWEEN 2020 AND 2023
  AND `GEO_LEVEL_DESC` = 'STATE'
  AND `STATE_NAME` IN ('ILLINOIS', 'IOWA', 'NEBRASKA')
  AND `COMMODITY_DESC` ILIKE '%corn%'
  AND `value` NOT LIKE '%(%)%'
  AND `value` IS NOT NULL
GROUP BY
  `YEAR`,
  `STATE_NAME`
ORDER BY
  `STATE_NAME`,
  `YEAR` DESC;


-- ==============================================================================
-- Query 5: Identify Data Quality Issues
-- ==============================================================================
-- Purpose: Find records that may have quality issues
-- Description: Useful for data validation and quality assurance

SELECT
  `COMMODITY_DESC`,
  `STATISTICCAT_DESC`,
  `STATE_NAME`,
  `YEAR`,
  COUNT(*) as total_records,
  SUM(CASE WHEN `value` IS NULL THEN 1 ELSE 0 END) as null_count,
  SUM(CASE WHEN `value` LIKE '%(%)%' THEN 1 ELSE 0 END) as withheld_or_estimate_count,
  ROUND(SUM(CASE WHEN `value` LIKE '%(%)%' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as percent_withheld
FROM
  `nass_eastus_bd_databricks`.`quickstats`.`quickstats`
WHERE
  `YEAR` = 2023
  AND `GEO_LEVEL_DESC` = 'STATE'
GROUP BY
  `COMMODITY_DESC`,
  `STATISTICCAT_DESC`,
  `STATE_NAME`,
  `YEAR`
HAVING
  SUM(CASE WHEN `value` LIKE '%(%)%' THEN 1 ELSE 0 END) > 0
ORDER BY
  percent_withheld DESC,
  `COMMODITY_DESC`;


-- ==============================================================================
-- Query 6: Summary Statistics by Commodity and State
-- ==============================================================================
-- Purpose: Generate comprehensive summary statistics
-- Description: Multi-level aggregation across commodity and state

SELECT
  `YEAR`,
  `COMMODITY_DESC`,
  `STATE_NAME`,
  `STATISTICCAT_DESC`,
  `UNIT_DESC`,
  COUNT(DISTINCT `SHORT_DESC`) as number_of_categories,
  COUNT(*) as record_count,
  ROUND(AVG(CAST(REPLACE(`value`, ',', '') AS DECIMAL(15, 2))), 2) as avg_value,
  ROUND(STDDEV(CAST(REPLACE(`value`, ',', '') AS DECIMAL(15, 2))), 2) as stddev_value
FROM
  `nass_eastus_bd_databricks`.`quickstats`.`quickstats`
WHERE
  `YEAR` BETWEEN 2021 AND 2023
  AND `GEO_LEVEL_DESC` = 'STATE'
  AND `value` NOT LIKE '%(%)%'
  AND `value` IS NOT NULL
GROUP BY
  `YEAR`,
  `COMMODITY_DESC`,
  `STATE_NAME`,
  `STATISTICCAT_DESC`,
  `UNIT_DESC`
ORDER BY
  `YEAR` DESC,
  `COMMODITY_DESC`,
  `STATE_NAME`;
