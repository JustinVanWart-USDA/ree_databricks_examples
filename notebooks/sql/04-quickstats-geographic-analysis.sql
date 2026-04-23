-- ==============================================================================
-- 04 - Quick Stats Geographic Analysis
-- ==============================================================================
-- Purpose: Analyze agricultural data by geographic regions and counties
-- Difficulty: 🔴 Advanced
-- Database: nass_eastus_bd_databricks.quickstats.quickstats
-- ==============================================================================


-- ==============================================================================
-- Query 1: County-Level Production Leaders
-- ==============================================================================
-- Purpose: Identify top-producing counties within a state
-- Description: County granularity provides detailed regional analysis

SELECT
  `YEAR`,
  `STATE_NAME`,
  `COUNTY_NAME`,
  `COMMODITY_DESC`,
  `STATISTICCAT_DESC`,
  `UNIT_DESC`,
  CAST(REPLACE(`value`, ',', '') AS BIGINT) as value_numeric,
  ROW_NUMBER() OVER (PARTITION BY `STATE_NAME`, `YEAR` ORDER BY 
    CAST(REPLACE(`value`, ',', '') AS BIGINT) DESC) as rank_in_state
FROM
  `nass_eastus_bd_databricks`.`quickstats`.`quickstats`
WHERE
  `YEAR` = 2023
  AND `GEO_LEVEL_DESC` = 'COUNTY'
  AND `STATE_NAME` = 'CALIFORNIA'
  AND `COMMODITY_DESC` ILIKE '%almonds%'
  AND `STATISTICCAT_DESC` ILIKE '%production%'
  AND `value` NOT LIKE '%(%)%'
  AND `value` IS NOT NULL
ORDER BY
  rank_in_state
LIMIT 25;


-- ==============================================================================
-- Query 2: State-Level Aggregation from County Data
-- ==============================================================================
-- Purpose: Aggregate county data to state level
-- Description: Demonstrates rolling up geographic levels

SELECT
  `YEAR`,
  `STATE_NAME`,
  `COMMODITY_DESC`,
  `STATISTICCAT_DESC`,
  `UNIT_DESC`,
  COUNT(DISTINCT `COUNTY_NAME`) as counties_reporting,
  ROUND(SUM(CAST(REPLACE(`value`, ',', '') AS DECIMAL(15, 0))), 0) as state_total,
  ROUND(AVG(CAST(REPLACE(`value`, ',', '') AS DECIMAL(15, 0))), 0) as county_average,
  ROUND(MIN(CAST(REPLACE(`value`, ',', '') AS DECIMAL(15, 0))), 0) as county_min,
  ROUND(MAX(CAST(REPLACE(`value`, ',', '') AS DECIMAL(15, 0))), 0) as county_max
FROM
  `nass_eastus_bd_databricks`.`quickstats`.`quickstats`
WHERE
  `YEAR` BETWEEN 2021 AND 2023
  AND `GEO_LEVEL_DESC` = 'COUNTY'
  AND `STATE_NAME` IN ('IOWA', 'ILLINOIS', 'INDIANA')
  AND `COMMODITY_DESC` ILIKE '%corn%'
  AND `STATISTICCAT_DESC` ILIKE '%production%'
  AND `value` NOT LIKE '%(%)%'
  AND `value` IS NOT NULL
GROUP BY
  `YEAR`,
  `STATE_NAME`,
  `COMMODITY_DESC`,
  `STATISTICCAT_DESC`,
  `UNIT_DESC`
ORDER BY
  `YEAR` DESC,
  `STATE_NAME`,
  state_total DESC;


-- ==============================================================================
-- Query 3: Geographic Concentration Analysis
-- ==============================================================================
-- Purpose: Understand production concentration within states
-- Description: Calculate Herfindahl index and concentration metrics

WITH county_production AS (
  SELECT
    `YEAR`,
    `STATE_NAME`,
    `COUNTY_NAME`,
    CAST(REPLACE(`value`, ',', '') AS DECIMAL(15, 0)) as production
  FROM
    `nass_eastus_bd_databricks`.`quickstats`.`quickstats`
  WHERE
    `GEO_LEVEL_DESC` = 'COUNTY'
    AND `COMMODITY_DESC` ILIKE '%corn%'
    AND `STATISTICCAT_DESC` ILIKE '%production%'
    AND `value` NOT LIKE '%(%)%'
    AND `value` IS NOT NULL
),
state_totals AS (
  SELECT
    `YEAR`,
    `STATE_NAME`,
    SUM(production) as state_total_production
  FROM
    county_production
  GROUP BY
    `YEAR`,
    `STATE_NAME`
)
SELECT
  cp.`YEAR`,
  cp.`STATE_NAME`,
  cp.`COUNTY_NAME`,
  cp.production,
  st.state_total_production,
  ROUND(cp.production * 100.0 / st.state_total_production, 2) as percent_of_state,
  ROUND(
    POWER(cp.production * 100.0 / st.state_total_production / 100.0, 2) * 10000,
    2
  ) as herfindahl_contribution
FROM
  county_production cp
  INNER JOIN state_totals st ON cp.`YEAR` = st.`YEAR` AND cp.`STATE_NAME` = st.`STATE_NAME`
WHERE
  cp.`YEAR` = 2023
  AND cp.`STATE_NAME` IN ('IOWA', 'ILLINOIS', 'NEBRASKA')
ORDER BY
  cp.`STATE_NAME`,
  percent_of_state DESC;


-- ==============================================================================
-- Query 4: Regional Commodity Specialization
-- ==============================================================================
-- Purpose: Identify what commodities dominate each region
-- Description: Shows commodity mix by state

SELECT
  `YEAR`,
  `STATE_NAME`,
  `COMMODITY_DESC`,
  ROUND(SUM(CAST(REPLACE(`value`, ',', '') AS DECIMAL(15, 0))), 0) as production,
  ROUND(
    SUM(CAST(REPLACE(`value`, ',', '') AS DECIMAL(15, 0))) * 100.0
    / SUM(SUM(CAST(REPLACE(`value`, ',', '') AS DECIMAL(15, 0)))) 
      OVER (PARTITION BY `YEAR`, `STATE_NAME`),
    2
  ) as percent_of_state_agriculture,
  ROW_NUMBER() OVER (PARTITION BY `YEAR`, `STATE_NAME` ORDER BY 
    SUM(CAST(REPLACE(`value`, ',', '') AS DECIMAL(15, 0))) DESC) as commodity_rank
FROM
  `nass_eastus_bd_databricks`.`quickstats`.`quickstats`
WHERE
  `YEAR` BETWEEN 2021 AND 2023
  AND `GEO_LEVEL_DESC` = 'STATE'
  AND `STATE_NAME` IN ('IOWA', 'CALIFORNIA', 'TEXAS', 'NEBRASKA', 'NORTH_CAROLINA')
  AND `STATISTICCAT_DESC` ILIKE '%production%'
  AND `value` NOT LIKE '%(%)%'
  AND `value` IS NOT NULL
GROUP BY
  `YEAR`,
  `STATE_NAME`,
  `COMMODITY_DESC`
HAVING
  commodity_rank <= 5
ORDER BY
  `YEAR` DESC,
  `STATE_NAME`,
  commodity_rank;


-- ==============================================================================
-- Query 5: Geographic Distance Analysis - Finding Similar Regions
-- ==============================================================================
-- Purpose: Compare similar states/regions to find patterns
-- Description: Standardized comparison of agricultural output

WITH state_metrics AS (
  SELECT
    `YEAR`,
    `STATE_NAME`,
    ROUND(AVG(CAST(REPLACE(`value`, ',', '') AS DECIMAL(10, 2))), 2) as avg_yield
  FROM
    `nass_eastus_bd_databricks`.`quickstats`.`quickstats`
  WHERE
    `GEO_LEVEL_DESC` = 'STATE'
    AND `COMMODITY_DESC` ILIKE '%corn%'
    AND `STATISTICCAT_DESC` ILIKE '%yield%'
    AND `value` NOT LIKE '%(%)%'
    AND `value` IS NOT NULL
  GROUP BY
    `YEAR`,
    `STATE_NAME`
)
SELECT
  a.`YEAR`,
  a.`STATE_NAME` as state_a,
  b.`STATE_NAME` as state_b,
  a.avg_yield as yield_a,
  b.avg_yield as yield_b,
  ROUND(ABS(a.avg_yield - b.avg_yield), 2) as yield_difference,
  ROUND(ABS(a.avg_yield - b.avg_yield) / a.avg_yield * 100, 2) as percent_difference
FROM
  state_metrics a
  CROSS JOIN state_metrics b
WHERE
  a.`YEAR` = b.`YEAR`
  AND a.`STATE_NAME` < b.`STATE_NAME`
  AND a.`YEAR` = 2023
  AND a.`STATE_NAME` IN ('IOWA', 'ILLINOIS', 'NEBRASKA', 'INDIANA')
  AND b.`STATE_NAME` IN ('IOWA', 'ILLINOIS', 'NEBRASKA', 'INDIANA')
ORDER BY
  yield_difference ASC;


-- ==============================================================================
-- Query 6: Watershed/National Analysis
-- ==============================================================================
-- Purpose: Analyze data at national and watershed levels
-- Description: Demonstrates non-county geographic levels

SELECT
  `YEAR`,
  `GEO_LEVEL_DESC`,
  `STATE_NAME`,
  `COMMODITY_DESC`,
  `STATISTICCAT_DESC`,
  `UNIT_DESC`,
  COUNT(DISTINCT CASE WHEN `GEO_LEVEL_DESC` = 'COUNTY' THEN `COUNTY_NAME` END) as counties,
  ROUND(AVG(CAST(REPLACE(`value`, ',', '') AS DECIMAL(15, 2))), 2) as avg_value,
  ROUND(SUM(CAST(REPLACE(`value`, ',', '') AS DECIMAL(15, 0))), 0) as total_value
FROM
  `nass_eastus_bd_databricks`.`quickstats`.`quickstats`
WHERE
  `YEAR` = 2023
  AND `GEO_LEVEL_DESC` IN ('NATIONAL', 'STATE', 'COUNTY')
  AND `COMMODITY_DESC` IN ('CORN', 'SOYBEANS', 'WHEAT')
  AND `STATISTICCAT_DESC` ILIKE '%production%'
  AND `value` NOT LIKE '%(%)%'
  AND `value` IS NOT NULL
GROUP BY
  `YEAR`,
  `GEO_LEVEL_DESC`,
  `STATE_NAME`,
  `COMMODITY_DESC`,
  `STATISTICCAT_DESC`,
  `UNIT_DESC`
ORDER BY
  `GEO_LEVEL_DESC`,
  total_value DESC
LIMIT 50;
