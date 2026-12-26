# Hospital Operations & Capacity Analytics (SQL + Power BI)

## Overview
End-to-end Healthcare Informatics project combining three anonymized hospital operational datasets:
1. **Patient Flow** (9,216 hospital encounters: admissions, wait times, satisfaction, demographics)
2. **Appointments & No-Shows** (~110,519 medical appointments)
3. **Daily Bed Occupancy** (Jan–Mar 2022 capacity data)

The goal is to evaluate hospital performance across patient admissions, waiting times, appointment cancellations/no-shows, departmental workload, and bed capacity.

## Tools Used
- **SQL (SQLite)** — data cleaning views, aggregations, CTEs, date parsing
- **Power BI Desktop** — Power Query (ETL), DAX measures & calculated columns, 4-page dashboard
- **Excel** — initial data profiling and inspection

## Data Cleaning Highlights
- Standardized raw imported columns (`c1..c14`) via SQL views
- Parsed dates correctly using locale (`English (United States)` / ISO appointments) and created `Month_Year` / `Appt_Month`
- Fixed dirty gender entry (`Femalemale` → `Female`)
- Filtered invalid age anomalies (`< 0` / extreme outliers)
- Handled null satisfaction scores and removed error rows while preserving valid records

## Key KPIs
- **Patient Flow:** 9,216 Patients | Admission Rate 50.04% | Avg Wait Time 35.26 mins | Avg Satisfaction 4.99/5
- **Appointments:** 110,519 Total | 22K No-Shows | 88K Attended | 20.19% No-Show Rate
- **Capacity:** Avg Bed Occupancy 478.56 beds | Peak 910 | Holiday Avg 461.54 | Non-Holiday Avg 485.47 | Period Change +795

## SQL Analysis (`queries.sql`)
- **Q0:** Clean `patient_flow` view
- **Q1:** Department bottlenecks (volume, avg wait time, avg satisfaction)
- **Q2:** Admission vs Not Admission comparison
- **Q3:** Monthly patient volume & wait-time trend
- **Q4:** Data quality audit (date range, missing satisfaction)
- **Q5:** Demographics by age group & gender
- **Q6:** High-volume + high-wait departments (CTE)
- **Q6B / Q7–Q10:** Appointments clean view, overall no-show rate, monthly trend, SMS/age group breakdown, neighbourhood hotspots (min 500 appointments)
- **Q10B / Q11–Q13:** Bed occupancy clean view, overall/holiday summary, monthly trend, top 10 daily occupancy surges

## Dashboard Pages (Power BI)
- **Page 1 – Executive Overview:** KPI cards, department workload vs wait-time combo chart, monthly admissions vs wait-time trend, admission donut, gender slicer.
- **Page 2 – Patient Insights:** Age-group wait/satisfaction combo chart, race volume distribution, gender comparison, department wait-vs-satisfaction scatter plot.
- **Page 3 – Appointments & No-Shows:** Appointment KPIs (110.5K total, 20.19% no-show), monthly volume vs no-show trend, top neighbourhoods by no-show rate, SMS reminder split, no-show rate by age.
- **Page 4 – Capacity & Bed Occupancy:** Occupancy KPIs (Avg 478.56, Peak 910, Holiday vs Non-Holiday), occupancy change table (+795), monthly occupancy bar chart, occupancy combo trend, holiday vs non-holiday donut.

## Key Insights
- **Appointment no-shows:** 20.19% overall (22K of 110.5K); 67.9% of appointments received no SMS reminder. Younger adults (15–30) show higher no-show rates (~25–28%) than older groups.
- **Geographic no-show hotspots:** Among neighbourhoods with 500+ appointments, **Santos Dumont (~28.9%)**, **Santa Clara (~26.5%)**, and **Itararé (~26.3%)** have the highest no-show rates and should be prioritised for reminders/outreach.
- **Patient flow documentation gap:** ~58% of records have `Department = None` (~5,400 patients) with lowest satisfaction (~4.95) → referral/triage recording gap.
- **Department waits:** Neurology has the highest avg wait (~36.8 mins); Gastroenterology has highest satisfaction (~5.8).
- **Monthly trend:** Patient volume stays steady (~450–500/month) while wait time fluctuates ~34.5–36.8 mins → staffing should align with peak-wait months.
- **Age & Gender:** Patients aged 76+ report lower satisfaction (~4.5–4.8) despite similar wait times; Male vs Female wait time & satisfaction are nearly identical.
- **Bed occupancy:** Avg 478.56 beds (peak 910), rising Jan→Mar; non-holiday occupancy (485.47) slightly exceeded holidays (461.54), with a total period-to-prior change of +795 bed-days.

## Screenshots
Located in `screenshots/`:
- `executive_overview.png`
- `patient_insights.png`
- `appointments_noshows.png`
- `capacity_bed_occupancy.png`
- SQL query result screenshots