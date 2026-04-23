-- ==============================================================================
-- 01 - Quick Stats Basic Queries
-- ==============================================================================
-- Purpose: Demonstrate fundamental SQL queries against USDA NASS Quick Stats
-- Difficulty: 🟢 Beginner
-- Database: nass_eastus_bd_databricks.quickstats.quickstats
-- ==============================================================================


-- ==============================================================================
-- Query 1: Simple Area Harvested
-- ==============================================================================
-- Purpose: Get harvested acres of corn for grain in a single state
-- Description: This is a basic query showing how to filter by commodity,
--              statistic category, state, and year.

SELECT
  `YEAR`,
  `STATE_NAME`,
  `SHORT_DESC`,
  `UNIT_DESC`,
  `value`
FROM
  `nass_eastus_bd_databricks`.`quickstats`.`quickstats`
WHERE
  `YEAR` = 2023
  AND `GEO_LEVEL_DESC` = 'STATE'
  AND `STATE_NAME` = 'IOWA'
  AND `COMMODITY_DESC` ILIKE '%corn%'
  AND `STATISTICCAT_DESC` ILIKE '%area%'
  AND `STATISTICCAT_DESC` ILIKE '%harvested%'
  AND `value` IS NOT NULL
ORDER BY
  `SHORT_DESC`;


-- ==============================================================================
-- Query 2: Get All Available Statistics for a Commodity
-- ==============================================================================
-- Purpose: Explore what statistics are available for corn
-- Description: Returns unique statistic categories for a given commodity

SELECT DISTINCT
  `COMMODITY_DESC`,
  `STATISTICCAT_DESC`,
  `UNIT_DESC`,
  COUNT(*) as record_count
FROM
  `nass_eastus_bd_databricks`.`quickstats`.`quickstats`
WHERE
  `COMMODITY_DESC` ILIKE '%corn%'
  AND `GEO_LEVEL_DESC` = 'STATE'
  AND `YEAR` = 2023
GROUP BY
  `COMMODITY_DESC`,
  `STATISTICCAT_DESC`,
  `UNIT_DESC`
ORDER BY
  `STATISTICCAT_DESC`;


-- ==============================================================================
-- Query 3: Trend Analysis - Yield Over Multiple Years
-- ==============================================================================
-- Purpose: Track corn yield trends from 2015 to 2023
-- Description: Shows how to aggregate and order by year for time series analysis

SELECT
  `YEAR`,
  `STATE_NAME`,
  `SHORT_DESC`,
  `UNIT_DESC`,
  CAST(REPLACE(`value`, ',', '') AS DECIMAL(10, 2)) as yield_value
FROM
  `nass_eastus_bd_databricks`.`quickstats`.`quickstats`
WHERE
  `STATE_NAME` = 'NEBRASKA'
  AND `COMMODITY_DESC` ILIKE '%corn%'
  AND `STATISTICCAT_DESC` ILIKE '%yield%'
  AND `GEO_LEVEL_DESC` = 'STATE'
  AND `YEAR` BETWEEN 2015 AND 2023
  AND `value` NOT LIKE '%(%)%'  -- Filter out non-numeric values like (D)
  AND `value` IS NOT NULL
ORDER BY
  `YEAR` DESC,
  `SHORT_DESC`;


-- ==============================================================================
-- Query 4: Value Column Cleaning Best Practices
-- ==============================================================================
-- Purpose: Demonstrate proper handling of the value column
-- Description: The value column is VARCHAR and contains commas, parentheses,
--              and special characters. This query shows how to clean it.

SELECT
  `YEAR`,
  `SHORT_DESC`,
  `value` as raw_value,
  REPLACE(`value`, ',', '') as value_without_commas,
  CAST(REPLACE(`value`, ',', '') AS DECIMAL(18, 2)) as numeric_value,
  CASE 
    WHEN `value` LIKE '%(%)%' THEN 'Non-numeric (withheld or estimate)'
    WHEN `value` IS NULL THEN 'Null'
    ELSE 'Valid numeric'
  END as value_type
FROM
  `nass_eastus_bd_databricks`.`quickstats`.`quickstats`
WHERE
  `STATE_NAME` = 'IOWA'
  AND `COMMODITY_DESC` ILIKE '%corn%'
  AND `YEAR` = 2023
  AND `GEO_LEVEL_DESC` = 'STATE'
LIMIT 20;


-- ==============================================================================
-- Query 5: Geographic Filtering - All States
-- ==============================================================================
-- Purpose: Get data for all states at once
-- Description: Demonstrates filtering by geographic level without specifying
--              individual states.

SELECT
  `YEAR`,
  `STATE_NAME`,
  `COMMODITY_DESC`,
  `STATISTICCAT_DESC`,
  COUNT(*) as record_count
FROM
  `nass_eastus_bd_databricks`.`quickstats`.`quickstats`
WHERE
  `YEAR` = 2023
  AND `GEO_LEVEL_DESC` = 'STATE'
  AND `COMMODITY_DESC` ILIKE '%soybeans%'
GROUP BY
  `YEAR`,
  `STATE_NAME`,
  `COMMODITY_DESC`,
  `STATISTICCAT_DESC`
ORDER BY
  `STATE_NAME`,
  `STATISTICCAT_DESC`;


-- ==============================================================================
-- Query 6: County-Level Data
-- ==============================================================================
-- Purpose: Get county-level granular data
-- Description: County-level data provides more geographic specificity

SELECT
  `YEAR`,
  `STATE_NAME`,
  `COUNTY_NAME`,
  `SHORT_DESC`,
  `value`
FROM
  `nass_eastus_bd_databricks`.`quickstats`.`quickstats`
WHERE
  `YEAR` = 2023
  AND `GEO_LEVEL_DESC` = 'COUNTY'
  AND `STATE_NAME` = 'CALIFORNIA'
  AND `COMMODITY_DESC` ILIKE '%almonds%'
  AND `STATISTICCAT_DESC` ILIKE '%production%'
  AND `value` IS NOT NULL
ORDER BY
  `COUNTY_NAME`,
  `SHORT_DESC`;
