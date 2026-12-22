# Healthcare Patient Flow Analytics (SQL + Power BI)

## Overview
End-to-end Healthcare Informatics project analyzing 9,216 anonymized hospital patient encounter records to uncover operational bottlenecks, seasonal congestion, admission patterns, and demographic differences in wait times and patient satisfaction.

## Tech Stack
- **SQL (SQLite)** — data cleaning view, aggregations, CTEs, date parsing
- **Power BI Desktop** — Power Query (ETL), DAX measures, 2-page interactive dashboard

## Data Cleaning Highlights
- Parsed DD/MM/YYYY dates with locale handling & fixed US-locale mismatch
- Created `Month_Year` for chronological trend analysis
- Fixed dirty gender value (`Femalemale` → `Female`)
- Handled null satisfaction scores and retained all 9,216 valid rows

## Key KPIs
- **Total Patients:** 9,216
- **Admission Rate:** 50.04%
- **Avg Wait Time:** 35.26 mins
- **Avg Satisfaction:** 4.99 / 5

## SQL Queries (`queries.sql`)
1. Clean view standardizing raw columns
2. Department bottlenecks (volume, avg wait, avg satisfaction)
3. Admission vs Not Admission comparison
4. Monthly patient volume & wait-time trend
5. Data quality audit
6. Demographics by age group & gender
7. High-volume + high-wait departments (CTE)

## Dashboard Pages
- **Page 1 – Executive Overview:** KPI cards, department volume vs wait-time combo chart, monthly volume vs wait-time trend, admission donut, gender slicer.
- **Page 2 – Patient Insights:** Age-group wait/satisfaction combo chart, race volume distribution, gender comparison, department wait-vs-satisfaction scatter plot.

## Key Insights
- ~58% of records have `Department = None` (~5,400 patients) with lowest satisfaction (~4.95) → referral/triage documentation gap.
- **Neurology** has the highest avg wait (~36.8 min); **Gastroenterology** has highest satisfaction (~5.8).
- Patient volume stays steady (~450–500/month) while wait time fluctuates ~34.5–36.8 mins → staffing should align with peak-wait months.
- Patients aged **76+** report noticeably lower satisfaction (~4.5–4.8) despite similar wait times → targeted elderly communication/support needed.
- Male vs Female wait time & satisfaction are nearly identical → equitable operational experience.
## SQL Output Screenshots
See `screenshots/` for query results:
- `sql_query_1.png` — Department bottlenecks (volume, avg wait time, avg satisfaction)
- `sql_query_2.png` — Monthly trend verification
- `sql_query_3.png` — Row count / data quality validation (9,216 rows)