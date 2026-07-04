-- 04_analysis_queries.sql
-- Portfolio analysis questions demonstrating job-ready SQL.

SET search_path TO net6g;

-- Q1. Which links are the most unreliable under each dependence scenario?
SELECT
    scenario_name,
    copula_name,
    link_id,
    from_node_id,
    to_node_id,
    ROUND(AVG(outage_flag::NUMERIC), 4) AS outage_rate,
    ROUND(AVG(latency_ms), 2) AS avg_latency_ms,
    ROUND(AVG(throughput_mbps), 2) AS avg_throughput_mbps
FROM v_link_daily_kpis
GROUP BY scenario_name, copula_name, link_id, from_node_id, to_node_id
ORDER BY scenario_name, outage_rate DESC, avg_latency_ms DESC;

-- Q2. What is the outage rate of each path?
SELECT
    scenario_name,
    copula_name,
    path_id,
    path_name,
    path_role,
    observation_days,
    ROUND(path_outage_rate, 4) AS path_outage_rate,
    ROUND(avg_path_latency_ms, 2) AS avg_path_latency_ms,
    ROUND(avg_bottleneck_throughput_mbps, 2) AS avg_bottleneck_throughput_mbps
FROM v_path_outage_rates
ORDER BY scenario_name, path_role DESC, path_outage_rate DESC;

-- Q3. How much does dependence increase primary-backup risk?
SELECT
    scenario_name,
    copula_name,
    primary_path_id,
    candidate_path_id,
    shared_link_count,
    dependent_node_count,
    observation_days,
    primary_outage_days,
    joint_outage_days,
    ROUND(marginal_backup_outage_prob, 4) AS marginal_backup_outage_prob,
    ROUND(conditional_backup_outage_prob, 4) AS conditional_backup_outage_prob,
    ROUND(delta_k_given_1, 4) AS dependence_penalty
FROM v_primary_backup_metrics
ORDER BY scenario_id, dependence_penalty DESC NULLS LAST;

-- Q4. Which backup path should be selected for each scenario?
SELECT
    scenario_name,
    copula_name,
    primary_path_id,
    candidate_path_id AS recommended_backup_path,
    shared_links,
    dependent_nodes,
    ROUND(conditional_backup_outage_prob, 4) AS conditional_backup_outage_prob,
    ROUND(selection_metric, 4) AS selection_metric
FROM v_recommended_backup_path
ORDER BY scenario_id;

-- Q5. Rolling 30-day reliability trend for each path.
WITH daily AS (
    SELECT
        observed_at,
        scenario_name,
        path_id,
        path_outage_flag
    FROM v_path_daily_status
)
SELECT
    observed_at,
    scenario_name,
    path_id,
    ROUND(
        AVG(path_outage_flag::NUMERIC) OVER (
            PARTITION BY scenario_name, path_id
            ORDER BY observed_at
            ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
        ),
        4
    ) AS rolling_30_day_outage_rate
FROM daily
ORDER BY scenario_name, path_id, observed_at;

-- Q6. Which nodes create the highest local reliability risk?
WITH node_link_events AS (
    SELECT
        scenario_name,
        from_node_id AS node_id,
        'outgoing' AS direction,
        outage_flag
    FROM v_link_daily_kpis
    UNION ALL
    SELECT
        scenario_name,
        to_node_id AS node_id,
        'incoming' AS direction,
        outage_flag
    FROM v_link_daily_kpis
)
SELECT
    scenario_name,
    node_id,
    direction,
    COUNT(*) AS observations,
    ROUND(AVG(outage_flag::NUMERIC), 4) AS local_link_outage_rate
FROM node_link_events
GROUP BY scenario_name, node_id, direction
ORDER BY scenario_name, local_link_outage_rate DESC;

-- Q7. SLA breach days: path is considered breached when outage occurs or latency exceeds 45 ms.
SELECT
    scenario_name,
    path_id,
    COUNT(*) FILTER (
        WHERE path_outage_flag = 1 OR estimated_path_latency_ms > 45
    ) AS sla_breach_days,
    COUNT(*) AS total_days,
    ROUND(
        COUNT(*) FILTER (
            WHERE path_outage_flag = 1 OR estimated_path_latency_ms > 45
        )::NUMERIC / COUNT(*),
        4
    ) AS sla_breach_rate
FROM v_path_daily_status
GROUP BY scenario_name, path_id
ORDER BY scenario_name, sla_breach_rate DESC;

-- Q8. Dashboard export: one row per candidate backup and scenario.
SELECT
    scenario_name,
    copula_name,
    primary_path_id,
    candidate_path_id,
    shared_link_count,
    dependent_node_count,
    ROUND(marginal_backup_outage_prob, 4) AS marginal_outage,
    ROUND(conditional_backup_outage_prob, 4) AS conditional_outage,
    ROUND(delta_k_given_1, 4) AS dependence_penalty,
    ROUND(selection_metric, 4) AS selection_metric
FROM v_primary_backup_metrics
ORDER BY scenario_id, selection_metric;
