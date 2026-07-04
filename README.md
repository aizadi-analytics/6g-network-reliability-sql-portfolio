# 6G Network Reliability Analytics — SQL Portfolio Project

A GitHub-ready SQL analytics project based on resilient multi-hop wireless networks.

## Project idea

This project translates a research topic — copula-based dependence modeling for resilient 6G multi-hop wireless networks — into a practical data analyst portfolio case study.

Instead of asking recruiters to read mathematical derivations, the repository shows that you can design a relational database, clean and model data, write advanced SQL, calculate business KPIs, and create dashboard-ready datasets.

## Business question

A telecom operations team wants to know:

> When the primary network route fails, which backup route should be selected to minimize service outage risk?

The analysis compares backup paths using:

- link-level outage rate
- path-level outage rate
- conditional backup outage after primary-path failure
- shared-link risk
- node-induced dependence risk
- recommendation ranking for backup-path selection

## Why this fits Data Analyst jobs in Europe

This project demonstrates skills commonly requested in European data analyst / BI analyst roles:

- SQL joins, CTEs, aggregate KPIs, window functions, ranking
- relational data modeling
- data quality checks
- dashboard-ready views for Power BI, Tableau, or Looker Studio
- KPI storytelling for telecom, infrastructure, IoT, or network operations
- reproducible GitHub project structure

## Dataset

The dataset is synthetic and safe to publish. It is inspired by a 10-node, 13-link multi-hop wireless topology.

Tables include:

- `dim_node`
- `dim_link`
- `dim_path`
- `bridge_path_link`
- `dim_copula_family`
- `simulation_scenario`
- `path_pair_features`
- `fact_link_observation`

The main fact table contains daily link observations across several dependence scenarios.

## Tools

- PostgreSQL
- SQL
- Optional: Power BI / Tableau for visualization

## How to run

Create a PostgreSQL database, then run:

```bash
psql -d your_database -f sql/01_schema.sql
psql -d your_database -f sql/02_load_data.sql
psql -d your_database -f sql/03_views.sql
psql -d your_database -f sql/04_analysis_queries.sql
```

Run data checks:

```bash
psql -d your_database -f sql/05_data_quality_checks.sql
```

## Suggested dashboard pages

### Page 1: Executive Reliability Overview

Cards:

- primary path outage rate
- best backup path
- conditional backup outage probability
- SLA breach rate

Charts:

- path outage rate by scenario
- rolling 30-day outage trend
- link reliability heatmap

### Page 2: Backup Path Selection

Charts:

- conditional outage by backup path
- dependence penalty by copula scenario
- shared-link count vs outage risk
- recommendation table

### Page 3: Network Risk Diagnostics

Charts:

- most unreliable links
- node incoming/outgoing outage rate
- latency and throughput trends

## Example portfolio summary

**6G Network Reliability Analytics SQL Project**  
Designed a PostgreSQL analytics database for synthetic telecom network reliability data. Built SQL views and queries to evaluate link outage rates, path reliability, conditional backup-path outage after primary route failure, and SLA breach risk. Used CTEs, window functions, ranking logic, bridge tables, and data quality checks to produce dashboard-ready outputs for BI reporting.

## Repository structure

```text
6g-network-reliability-sql-portfolio/
├── data/
│   ├── dim_node.csv
│   ├── dim_link.csv
│   ├── dim_path.csv
│   ├── bridge_path_link.csv
│   ├── dim_copula_family.csv
│   ├── simulation_scenario.csv
│   ├── path_pair_features.csv
│   └── fact_link_observation.csv
├── sql/
│   ├── 01_schema.sql
│   ├── 02_load_data.sql
│   ├── 03_views.sql
│   ├── 04_analysis_queries.sql
│   └── 05_data_quality_checks.sql
├── docs/
│   ├── github_profile_description.md
│   └── dashboard_plan.md
└── README.md
```

## Notes

The dataset is synthetic and generated for portfolio use. It does not contain private or production network data.
