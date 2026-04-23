-- ==============================================================================
-- 03 - Quick Stats Advanced Analysis
-- ==============================================================================
-- Purpose: Complex analytical queries for USDA NASS Quick Stats
-- Difficulty: 🔴 Advanced
-- Database: nass_eastus_bd_databricks.quickstats.quickstats
-- ==============================================================================


-- ==============================================================================
-- Query 1: Commodity Ranking by Production (Multi-Year Analysis)
-- ==============================================================================
-- Purpose: Rank commodities within states based on production volume
-- Description: Uses ROW_NUMBER and window functions for ranking

WITH production_data AS (
  SELECT
    `YEAR`,
    `STATE_NAME`,
    `COMMODITY_DESC`,
    CAST(REPLACE(`value`, ',', '') AS BIGINT) as production
  FROM
    `nass_eastus_bd_databricks`.`quickstats`.`quickstats`
  WHERE
    `GEO_LEVEL_DESC` = 'STATE'
    AND `STATISTICCAT_DESC` ILIKE '%production%'
    AND `value` NOT LIKE '%(%)%'
    AND `value` IS NOT NULL
)
SELECT
  `YEAR`,
  `STATE_NAME`,
  `COMMODITY_DESC`,
  production,
  ROW_NUMBER() OVER (PARTITION BY `YEAR`, `STATE_NAME` ORDER BY production DESC) as rank_in_state,
  ROUND(
    production * 100.0 / SUM(production) OVER (PARTITION BY `YEAR`, `STATE_NAME`),
    2
  ) as percent_of_state_total
FROM
  production_data
WHERE
  `YEAR` IN (2021, 2022, 2023)
  AND `STATE_NAME` IN ('IOWA', 'ILLINOIS', 'NEBRASKA', 'MINNESOTA')
ORDER BY
  `YEAR` DESC,
  `STATE_NAME`,
  rank_in_state;


-- ==============================================================================
-- Query 2: Regional Analysis - Corn Belt Production Trends
-- ==============================================================================
-- Purpose: Analyze production trends across the Corn Belt region
-- Description: Group multiple states and compare trends

SELECT
  `YEAR`,
  'CORN BELT' as region,
  `COMMODITY_DESC`,
  `STATISTICCAT_DESC`,
  `UNIT_DESC`,
  COUNT(DISTINCT `STATE_NAME`) as states_represented,
  ROUND(AVG(CAST(REPLACE(`value`, ',', '') AS DECIMAL(15, 2))), 2) as regional_average,
  ROUND(SUM(CAST(REPLACE(`value`, ',', '') AS DECIMAL(15, 0))), 0) as regional_total
FROM
  `nass_eastus_bd_databricks`.`quickstats`.`quickstats`
WHERE
  `GEO_LEVEL_DESC` = 'STATE'
  AND `STATE_NAME` IN ('IOWA', 'ILLINOIS', 'INDIANA', 'NEBRASKA', 'MISSOURI', 'MINNESOTA', 'WISCONSIN', 'OHIO')
  AND `COMMODITY_DESC` ILIKE '%corn%'
  AND `YEAR` BETWEEN 2015 AND 2023
  AND `value` NOT LIKE '%(%)%'
  AND `value` IS NOT NULL
GROUP BY
  `YEAR`,
  `COMMODITY_DESC`,
  `STATISTICCAT_DESC`,
  `UNIT_DESC`
ORDER BY
  `YEAR` DESC,
  `STATISTICCAT_DESC`;


-- ==============================================================================
-- Query 3: Efficiency Analysis - Acres to Production Ratio
-- ==============================================================================
-- Purpose: Calculate production efficiency (yield per acre)
-- Description: Join-like aggregation to relate different statistics

WITH acreage AS (
  SELECT
    `YEAR`,
    `STATE_NAME`,
    CAST(REPLACE(`value`, ',', '') AS DECIMAL(12, 0)) as acres
  FROM
    `nass_eastus_bd_databricks`.`quickstats`.`quickstats`
  WHERE
    `GEO_LEVEL_DESC` = 'STATE'
    AND `COMMODITY_DESC` ILIKE '%corn%'
    AND `STATISTICCAT_DESC` ILIKE '%area%harvested%'
    AND `value` NOT LIKE '%(%)%'
    AND `value` IS NOT NULL
),
production AS (
  SELECT
    `YEAR`,
    `STATE_NAME`,
    CAST(REPLACE(`value`, ',', '') AS DECIMAL(15, 0)) as production
  FROM
    `nass_eastus_bd_databricks`.`quickstats`.`quickstats`
  WHERE
    `GEO_LEVEL_DESC` = 'STATE'
    AND `COMMODITY_DESC` ILIKE '%corn%'
    AND `STATISTICCAT_DESC` ILIKE '%production%'
    AND `value` NOT LIKE '%(%)%'
    AND `value` IS NOT NULL
)
SELECT
  a.`YEAR`,
  a.`STATE_NAME`,
  a.acres as harvested_acres,
  p.production as total_production,
  ROUND(p.production / a.acres, 2) as efficiency_ratio
FROM
  acreage a
  INNER JOIN production p ON a.`YEAR` = p.`YEAR` AND a.`STATE_NAME` = p.`STATE_NAME`
WHERE
  a.`YEAR` BETWEEN 2020 AND 2023
ORDER BY
  a.`YEAR` DESC,
  efficiency_ratio DESC;


-- ==============================================================================
-- Query 4: Time Series Decomposition - Trend and Volatility
-- ==============================================================================
-- Purpose: Analyze yield trends and volatility over time
-- Description: Calculate moving averages and volatility metrics

WITH yearly_yields AS (
  SELECT
    `YEAR`,
    `STATE_NAME`,
    CAST(REPLACE(`value`, ',', '') AS DECIMAL(10, 2)) as yield_value
  FROM
    `nass_eastus_bd_databricks`.`quickstats`.`quickstats`
  WHERE
    `GEO_LEVEL_DESC` = 'STATE'
    AND `STATE_NAME` IN ('IOWA', 'ILLINOIS', 'NEBRASKA')
    AND `COMMODITY_DESC` ILIKE '%corn%'
    AND `STATISTICCAT_DESC` ILIKE '%yield%'
    AND `value` NOT LIKE '%(%)%'
    AND `value` IS NOT NULL
)
SELECT
  `YEAR`,
  `STATE_NAME`,
  yield_value,
  ROUND(
    AVG(yield_value) OVER (PARTITION BY `STATE_NAME` ORDER BY `YEAR` ROWS BETWEEN 2 PRECEDING AND CURRENT ROW),
    2
  ) as three_year_moving_avg,
  ROUND(
    STDDEV(yield_value) OVER (PARTITION BY `STATE_NAME` ORDER BY `YEAR` ROWS BETWEEN 2 PRECEDING AND CURRENT ROW),
    2
  ) as three_year_volatility,
  ROUND(
    yield_value - AVG(yield_value) OVER (PARTITION BY `STATE_NAME`),
    2
  ) as deviation_from_mean
FROM
  yearly_yields
WHERE
  `YEAR` BETWEEN 2010 AND 2023
ORDER BY
  `STATE_NAME`,
  `YEAR` DESC;


-- ==============================================================================
-- Query 5: Comparative Performance Matrix
-- ==============================================================================
-- Purpose: Create a comparison matrix of states across multiple metrics
-- Description: Conditional aggregation for side-by-side state comparison

SELECT
  `YEAR`,
  MAX(CASE WHEN `STATE_NAME` = 'IOWA' AND `STATISTICCAT_DESC` ILIKE '%yield%' 
       THEN CAST(REPLACE(`value`, ',', '') AS DECIMAL(10, 2)) END) as iowa_yield,
  MAX(CASE WHEN `STATE_NAME` = 'ILLINOIS' AND `STATISTICCAT_DESC` ILIKE '%yield%' 
       THEN CAST(REPLACE(`value`, ',', '') AS DECIMAL(10, 2)) END) as illinois_yield,
  MAX(CASE WHEN `STATE_NAME` = 'NEBRASKA' AND `STATISTICCAT_DESC` ILIKE '%yield%' 
       THEN CAST(REPLACE(`value`, ',', '') AS DECIMAL(10, 2)) END) as nebraska_yield,
  MAX(CASE WHEN `STATE_NAME` = 'INDIANA' AND `STATISTICCAT_DESC` ILIKE '%yield%' 
       THEN CAST(REPLACE(`value`, ',', '') AS DECIMAL(10, 2)) END) as indiana_yield,
  ROUND(
    AVG(CAST(REPLACE(`value`, ',', '') AS DECIMAL(10, 2))) 
    FILTER (WHERE `STATISTICCAT_DESC` ILIKE '%yield%'),
    2
  ) as corn_belt_avg
FROM
  `nass_eastus_bd_databricks`.`quickstats`.`quickstats`
WHERE
  `GEO_LEVEL_DESC` = 'STATE'
  AND `STATE_NAME` IN ('IOWA', 'ILLINOIS', 'NEBRASKA', 'INDIANA')
  AND `COMMODITY_DESC` ILIKE '%corn%'
  AND `STATISTICCAT_DESC` ILIKE '%yield%'
  AND `value` NOT LIKE '%(%)%'
  AND `value` IS NOT NULL
GROUP BY
  `YEAR`
ORDER BY
  `YEAR` DESC;


-- ==============================================================================
-- Query 6: Data Coverage Analysis - Understanding Available Data
-- ==============================================================================
-- Purpose: Analyze what data is available for different commodities/statistics
-- Description: Helps identify completeness of data across dimensions

SELECT
  `COMMODITY_DESC`,
  COUNT(DISTINCT `YEAR`) as years_available,
  MIN(`YEAR`) as first_year,
  MAX(`YEAR`) as last_year,
  COUNT(DISTINCT `STATE_NAME`) as states_with_data,
  COUNT(DISTINCT `STATISTICCAT_DESC`) as statistic_categories,
  COUNT(DISTINCT `UNIT_DESC`) as unit_types,
  COUNT(*) as total_records,
  SUM(CASE WHEN `value` IS NULL THEN 1 ELSE 0 END) as null_values,
  SUM(CASE WHEN `value` LIKE '%(%)%' THEN 1 ELSE 0 END) as withheld_estimates
FROM
  `nass_eastus_bd_databricks`.`quickstats`.`quickstats`
WHERE
  `GEO_LEVEL_DESC` = 'STATE'
  AND `YEAR` >= 2015
GROUP BY
  `COMMODITY_DESC`
ORDER BY
  total_records DESC,
  `COMMODITY_DESC`;
