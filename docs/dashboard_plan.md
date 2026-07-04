# Dashboard plan

## Page 1 — Reliability Overview

Audience: network operations manager.

Main question: Is the network reliable enough under each scenario?

Visuals:

1. KPI cards:
   - primary path outage rate
   - best backup path
   - conditional outage probability
   - SLA breach rate

2. Bar chart:
   - path outage rate by scenario and path

3. Line chart:
   - rolling 30-day outage rate

4. Table:
   - top 10 unreliable links

## Page 2 — Backup Path Decision

Audience: data analyst / network planner.

Main question: Which backup path should be selected after primary failure?

Visuals:

1. Ranking table:
   - scenario
   - candidate path
   - conditional outage
   - dependence penalty
   - shared links
   - dependent nodes
   - selection metric

2. Scatter plot:
   - x-axis: shared_link_count
   - y-axis: conditional_backup_outage_prob
   - size: dependent_node_count

3. Bar chart:
   - dependence penalty by scenario and candidate path

## Page 3 — Diagnostics

Audience: engineering support team.

Main question: Which nodes or links create reliability risk?

Visuals:

1. Heatmap:
   - link by scenario
   - outage rate

2. Bar chart:
   - local node outage rate by incoming/outgoing direction

3. Line chart:
   - latency trend by path

## Power BI / Tableau data source

Use these views:

- `net6g.v_link_daily_kpis`
- `net6g.v_path_daily_status`
- `net6g.v_path_outage_rates`
- `net6g.v_primary_backup_metrics`
- `net6g.v_recommended_backup_path`
