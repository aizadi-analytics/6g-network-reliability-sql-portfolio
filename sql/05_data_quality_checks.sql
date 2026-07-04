-- 05_data_quality_checks.sql
-- Data quality checks that show analyst discipline.

SET search_path TO net6g;

-- Check 1: orphan links in path bridge table. Expected result: zero rows.
SELECT bpl.*
FROM bridge_path_link bpl
LEFT JOIN dim_link dl ON dl.link_id = bpl.link_id
WHERE dl.link_id IS NULL;

-- Check 2: duplicate link observations. Expected result: zero rows.
SELECT observed_at, scenario_id, link_id, COUNT(*) AS row_count
FROM fact_link_observation
GROUP BY observed_at, scenario_id, link_id
HAVING COUNT(*) > 1;

-- Check 3: invalid KPI values. Expected result: zero rows.
SELECT *
FROM fact_link_observation
WHERE latency_ms < 0
   OR throughput_mbps < 0
   OR outage_flag NOT IN (0,1)
   OR instantaneous_snr_db IS NULL;

-- Check 4: missing observation days by scenario and link.
WITH expected AS (
    SELECT
        s.scenario_id,
        l.link_id,
        gs::DATE AS observed_at
    FROM simulation_scenario s
    CROSS JOIN dim_link l
    CROSS JOIN generate_series(
        (SELECT MIN(observed_at) FROM fact_link_observation),
        (SELECT MAX(observed_at) FROM fact_link_observation),
        INTERVAL '1 day'
    ) AS gs
)
SELECT expected.*
FROM expected
LEFT JOIN fact_link_observation flo
  ON flo.scenario_id = expected.scenario_id
 AND flo.link_id = expected.link_id
 AND flo.observed_at = expected.observed_at
WHERE flo.observation_id IS NULL
ORDER BY scenario_id, link_id, observed_at;
