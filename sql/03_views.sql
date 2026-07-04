-- 03_views.sql
-- Dashboard-ready analytical views.

SET search_path TO net6g;

CREATE OR REPLACE VIEW v_link_daily_kpis AS
SELECT
    flo.observed_at,
    flo.scenario_id,
    ss.scenario_name,
    cf.copula_name,
    flo.link_id,
    dl.from_node_id,
    dl.to_node_id,
    flo.instantaneous_snr_db,
    flo.avg_snr_db,
    flo.outage_flag,
    flo.latency_ms,
    flo.throughput_mbps,
    CASE
        WHEN flo.instantaneous_snr_db - dl.snr_threshold_db < 0 THEN 'outage'
        WHEN flo.instantaneous_snr_db - dl.snr_threshold_db < 2 THEN 'at_risk'
        ELSE 'healthy'
    END AS link_health_status
FROM fact_link_observation flo
JOIN dim_link dl ON dl.link_id = flo.link_id
JOIN simulation_scenario ss ON ss.scenario_id = flo.scenario_id
JOIN dim_copula_family cf ON cf.copula_family_id = ss.copula_family_id;

CREATE OR REPLACE VIEW v_path_daily_status AS
SELECT
    flo.observed_at,
    flo.scenario_id,
    ss.scenario_name,
    cf.copula_name,
    bpl.path_id,
    dp.path_name,
    dp.path_role,
    MAX(flo.outage_flag) AS path_outage_flag,
    MIN(flo.instantaneous_snr_db) AS min_snr_db,
    AVG(flo.instantaneous_snr_db) AS avg_snr_db,
    SUM(flo.latency_ms) AS estimated_path_latency_ms,
    MIN(flo.throughput_mbps) AS bottleneck_throughput_mbps,
    COUNT(*) AS hop_count
FROM fact_link_observation flo
JOIN bridge_path_link bpl ON bpl.link_id = flo.link_id
JOIN dim_path dp ON dp.path_id = bpl.path_id
JOIN simulation_scenario ss ON ss.scenario_id = flo.scenario_id
JOIN dim_copula_family cf ON cf.copula_family_id = ss.copula_family_id
GROUP BY
    flo.observed_at, flo.scenario_id, ss.scenario_name, cf.copula_name,
    bpl.path_id, dp.path_name, dp.path_role;

CREATE OR REPLACE VIEW v_path_outage_rates AS
SELECT
    scenario_id,
    scenario_name,
    copula_name,
    path_id,
    path_name,
    path_role,
    COUNT(*) AS observation_days,
    AVG(path_outage_flag::NUMERIC) AS path_outage_rate,
    AVG(estimated_path_latency_ms) AS avg_path_latency_ms,
    AVG(bottleneck_throughput_mbps) AS avg_bottleneck_throughput_mbps
FROM v_path_daily_status
GROUP BY scenario_id, scenario_name, copula_name, path_id, path_name, path_role;

CREATE OR REPLACE VIEW v_primary_backup_metrics AS
WITH paired AS (
    SELECT
        primary_status.observed_at,
        primary_status.scenario_id,
        primary_status.scenario_name,
        primary_status.copula_name,
        primary_status.path_id AS primary_path_id,
        backup_status.path_id AS candidate_path_id,
        primary_status.path_outage_flag AS primary_outage_flag,
        backup_status.path_outage_flag AS candidate_outage_flag
    FROM v_path_daily_status primary_status
    JOIN v_path_daily_status backup_status
      ON backup_status.observed_at = primary_status.observed_at
     AND backup_status.scenario_id = primary_status.scenario_id
     AND backup_status.path_role = 'backup'
    WHERE primary_status.path_role = 'primary'
),
agg AS (
    SELECT
        scenario_id,
        scenario_name,
        copula_name,
        primary_path_id,
        candidate_path_id,
        COUNT(*) AS observation_days,
        AVG(candidate_outage_flag::NUMERIC) AS marginal_backup_outage_prob,
        SUM(CASE WHEN primary_outage_flag = 1 THEN 1 ELSE 0 END) AS primary_outage_days,
        SUM(CASE WHEN primary_outage_flag = 1 AND candidate_outage_flag = 1 THEN 1 ELSE 0 END) AS joint_outage_days,
        SUM(CASE WHEN primary_outage_flag = 1 AND candidate_outage_flag = 0 THEN 1 ELSE 0 END) AS successful_backup_days_after_primary_failure
    FROM paired
    GROUP BY scenario_id, scenario_name, copula_name, primary_path_id, candidate_path_id
)
SELECT
    agg.*,
    ppf.shared_link_count,
    ppf.dependent_node_count,
    ppf.shared_links,
    ppf.dependent_nodes,
    joint_outage_days::NUMERIC / NULLIF(primary_outage_days, 0) AS conditional_backup_outage_prob,
    (joint_outage_days::NUMERIC / NULLIF(primary_outage_days, 0)) - marginal_backup_outage_prob AS delta_k_given_1,
    -- A simple analyst-friendly score: lower conditional outage is best;
    -- small penalties make topology risk visible in ranking.
    (joint_outage_days::NUMERIC / NULLIF(primary_outage_days, 0))
        + 0.01 * ppf.shared_link_count
        + 0.005 * ppf.dependent_node_count AS selection_metric
FROM agg
JOIN path_pair_features ppf
  ON ppf.primary_path_id = agg.primary_path_id
 AND ppf.candidate_path_id = agg.candidate_path_id;

CREATE OR REPLACE VIEW v_recommended_backup_path AS
SELECT *
FROM (
    SELECT
        *,
        RANK() OVER (
            PARTITION BY scenario_id, primary_path_id
            ORDER BY selection_metric ASC, conditional_backup_outage_prob ASC
        ) AS recommendation_rank
    FROM v_primary_backup_metrics
) ranked
WHERE recommendation_rank = 1;
