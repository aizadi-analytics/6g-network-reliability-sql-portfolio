-- 01_schema.sql
-- PostgreSQL schema for a telecom network reliability analytics portfolio project.
-- Domain: resilient 6G multi-hop wireless networks, inspired by copula-based outage analysis.

DROP SCHEMA IF EXISTS net6g CASCADE;
CREATE SCHEMA net6g;
SET search_path TO net6g;

CREATE TABLE dim_node (
    node_id           TEXT PRIMARY KEY,
    node_label        TEXT NOT NULL,
    node_type         TEXT NOT NULL CHECK (node_type IN ('source', 'relay', 'destination')),
    region            TEXT NOT NULL,
    latitude          NUMERIC(9,6),
    longitude         NUMERIC(9,6)
);

CREATE TABLE dim_link (
    link_id            TEXT PRIMARY KEY,
    from_node_id       TEXT NOT NULL REFERENCES dim_node(node_id),
    to_node_id         TEXT NOT NULL REFERENCES dim_node(node_id),
    distance_km        NUMERIC(8,3) NOT NULL CHECK (distance_km > 0),
    path_loss_exponent NUMERIC(4,2) NOT NULL CHECK (path_loss_exponent > 2),
    snr_threshold_db   NUMERIC(8,3) NOT NULL
);

CREATE TABLE dim_path (
    path_id            TEXT PRIMARY KEY,
    path_name          TEXT NOT NULL,
    path_role          TEXT NOT NULL CHECK (path_role IN ('primary', 'backup'))
);

CREATE TABLE bridge_path_link (
    path_id            TEXT NOT NULL REFERENCES dim_path(path_id),
    link_id            TEXT NOT NULL REFERENCES dim_link(link_id),
    hop_order          INT NOT NULL CHECK (hop_order > 0),
    PRIMARY KEY (path_id, link_id),
    UNIQUE (path_id, hop_order)
);

CREATE TABLE dim_copula_family (
    copula_family_id   INT PRIMARY KEY,
    copula_name        TEXT NOT NULL UNIQUE,
    tail_dependence_type TEXT NOT NULL,
    description        TEXT
);

CREATE TABLE simulation_scenario (
    scenario_id        INT PRIMARY KEY,
    scenario_name      TEXT NOT NULL UNIQUE,
    copula_family_id   INT NOT NULL REFERENCES dim_copula_family(copula_family_id),
    kendall_tau        NUMERIC(5,3) NOT NULL CHECK (kendall_tau >= 0 AND kendall_tau <= 1),
    shared_link_outage_prob NUMERIC(8,5) NOT NULL CHECK (shared_link_outage_prob >= 0),
    notes              TEXT
);

CREATE TABLE path_pair_features (
    primary_path_id    TEXT NOT NULL REFERENCES dim_path(path_id),
    candidate_path_id  TEXT NOT NULL REFERENCES dim_path(path_id),
    shared_link_count  INT NOT NULL CHECK (shared_link_count >= 0),
    dependent_node_count INT NOT NULL CHECK (dependent_node_count >= 0),
    shared_links       TEXT,
    dependent_nodes    TEXT,
    PRIMARY KEY (primary_path_id, candidate_path_id)
);

CREATE TABLE fact_link_observation (
    observation_id      BIGINT PRIMARY KEY,
    observed_at         DATE NOT NULL,
    scenario_id         INT NOT NULL REFERENCES simulation_scenario(scenario_id),
    link_id             TEXT NOT NULL REFERENCES dim_link(link_id),
    avg_snr_db          NUMERIC(10,3) NOT NULL,
    instantaneous_snr_db NUMERIC(10,3) NOT NULL,
    outage_flag         INT NOT NULL CHECK (outage_flag IN (0,1)),
    latency_ms          NUMERIC(10,3) NOT NULL CHECK (latency_ms >= 0),
    throughput_mbps     NUMERIC(10,3) NOT NULL CHECK (throughput_mbps >= 0),
    UNIQUE (observed_at, scenario_id, link_id)
);

CREATE INDEX idx_fact_link_observation_date
    ON fact_link_observation(observed_at);

CREATE INDEX idx_fact_link_observation_scenario_link_date
    ON fact_link_observation(scenario_id, link_id, observed_at);

CREATE INDEX idx_bridge_path_link_link
    ON bridge_path_link(link_id);
