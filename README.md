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

# Hospital Operations & Capacity Analytics (SQL + Power BI)

## Overview
End-to-end Healthcare Informatics project combining three anonymized hospital operational datasets:
1. **Patient Flow** (9,216 hospital encounters)
2. **Appointments & No-Shows** (~110,519 medical appointments)
3. **Daily Bed Occupancy** (Jan–Mar 2022 capacity data)

The goal is to evaluate hospital performance across admissions, waiting times, appointment attendance, departmental workload, and bed capacity.

## Tools Used
- **SQL (SQLite)** — data cleaning views, aggregations, CTEs, date parsing
- **Power BI Desktop** — Power Query (ETL), DAX measures & calculated columns, 4-page dashboard
- **Excel** — initial data inspection

## Data Cleaning Highlights
- Standardized raw imported columns (`c1..c14`) via SQL views
- Parsed mixed/ISO date formats using correct locale (`English (US)` for M/D/YYYY and ISO appointments)
- Built `Month_Year` / `Appt_Month` fields for chronological trends
- Fixed dirty gender entry (`Femalemale` → `Female`)
- Filtered invalid age anomalies (`< 0` and extreme outliers)
- Handled null satisfaction scores

## Key KPIs
- **Patient Flow:** 9,216 Patients | Admission Rate 50.04% | Avg Wait Time 35.26 mins | Avg Satisfaction 4.99/5
- **Appointments:** 110,519 Total | 22K No-Shows | 88K Attended | 20.19% No-Show Rate
- **Capacity:** Avg Bed Occupancy 478.56 beds | Peak 910 | Holiday Avg 461.54 | Non-Holiday Avg 485.47

## SQL Analysis (`queries.sql`)
- Q0: Clean `patient_flow` view
- Q1: Department bottlenecks (volume, avg wait time, satisfaction)
- Q2: Admission vs Not Admission comparison
- Q3: Monthly volume & wait-time trend
- Q4: Data quality audit
- Q5: Age group & gender demographics
- Q6: High-volume, high-wait departments (CTE)
- Q7–Q10: Appointment no-show rate overall, monthly trend, SMS/age group, and neighbourhood analysis
- Q11–Q13: Bed occupancy summary, monthly trend, and largest daily surges

## Dashboard Pages (Power BI)
1. **Executive Overview** — KPI cards, department workload vs wait time, monthly admissions vs wait time, admission split, gender slicer.
2. **Patient Insights** — Age-group wait/satisfaction, race volume, gender comparison, department wait-vs-satisfaction scatter plot.
3. **Appointments & No-Shows** — Appointment KPIs, monthly volume vs no-show rate, top neighbourhoods by no-show rate, SMS reminder split, age distribution.
4. **Capacity & Bed Occupancy** — Occupancy KPIs, monthly occupancy trend, holiday vs non-holiday split, daily occupancy change.

## Key Insights
- **Appointment no-shows:** 20.19% overall (22K of 110.5K); 67.9% received no SMS reminder. Younger adults (15–30) show higher no-show rates (~25–28%) than older groups.
- **Geographic hotspots:** Neighbourhoods with 500+ appointments—Santos Dumont (~28.9%), Santa Clara (~26.5%), Itararé (~26.3%)—should be prioritised for reminder/outreach programs.
- **Patient flow:** ~58% of records had `Department = None` (~5,400 patients) with lowest satisfaction (~4.95) → referral/triage documentation gap.
- **Wait times:** Neurology highest avg wait (~36.8 mins); Gastroenterology highest satisfaction (~5.8).
- **Demographics:** Patients aged 76+ report lower satisfaction despite similar wait times; Male vs Female operational experience is nearly identical.
- **Capacity:** Bed occupancy averaged 478.56 beds (peak 910), rising from January to March; non-holiday occupancy (485.47) slightly exceeded holidays (461.54), with a total period-to-prior change of +795 bed-days.

## Screenshots
Located in `screenshots/`:
- `executive_overview.png`
- `patient_insights.png`
- `appointments_noshows.png`
- `capacity_bed_occupancy.png`
- SQL query result screenshots