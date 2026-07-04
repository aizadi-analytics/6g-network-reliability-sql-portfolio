-- 02_load_data.sql
-- Run from the project root with psql:
-- psql -d your_database -f sql/01_schema.sql
-- psql -d your_database -f sql/02_load_data.sql

SET search_path TO net6g;

\copy dim_node FROM 'data/dim_node.csv' WITH (FORMAT csv, HEADER true);
\copy dim_link FROM 'data/dim_link.csv' WITH (FORMAT csv, HEADER true);
\copy dim_path FROM 'data/dim_path.csv' WITH (FORMAT csv, HEADER true);
\copy bridge_path_link FROM 'data/bridge_path_link.csv' WITH (FORMAT csv, HEADER true);
\copy dim_copula_family FROM 'data/dim_copula_family.csv' WITH (FORMAT csv, HEADER true);
\copy simulation_scenario FROM 'data/simulation_scenario.csv' WITH (FORMAT csv, HEADER true);
\copy path_pair_features FROM 'data/path_pair_features.csv' WITH (FORMAT csv, HEADER true);
\copy fact_link_observation FROM 'data/fact_link_observation.csv' WITH (FORMAT csv, HEADER true);

ANALYZE;
