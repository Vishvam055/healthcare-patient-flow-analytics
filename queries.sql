-- ============================================================
-- Healthcare Patient Flow Analytics - SQL Queries
-- Dataset: healthcare_analytics_patient_flow_data
-- Tool: SQLite
-- ============================================================

-- ============================================================
-- Q0: Data Cleaning View (patient_flow)
-- Why: Renames raw columns c1-c11, sets correct data types,
-- removes the stray header row, and handles blank satisfaction scores.
-- ============================================================
CREATE VIEW patient_flow AS
SELECT
    c1 AS Patient_ID,
    c2 AS Admission_Date,
    c3 AS Admission_Time,
    c4 AS Patient_Name,
    c5 AS Gender,
    CAST(c6 AS INTEGER) AS Age,
    c7 AS Race,
    c8 AS Department_Referral,
    c9 AS Admission_Status,
    CAST(NULLIF(TRIM(c10), '') AS REAL) AS Satisfaction_Score,
    CAST(c11 AS INTEGER) AS Wait_Time
FROM healthcare_analytics_patient_flow_data
WHERE c1 <> 'Patient Id' AND c1 IS NOT NULL;


-- ============================================================
-- Q1: Department Bottlenecks
-- Why: Finds which departments have the highest average wait time
-- and lowest patient satisfaction, to guide staffing/resource planning.
-- ============================================================
SELECT
    Department_Referral,
    COUNT(*) AS Total_Patients,
    ROUND(AVG(Wait_Time), 2) AS Avg_Wait_Time,
    ROUND(AVG(Satisfaction_Score), 2) AS Avg_Satisfaction
FROM patient_flow
GROUP BY Department_Referral
ORDER BY Avg_Wait_Time DESC;


-- ============================================================
-- Q2: Admission vs Not Admission Comparison
-- Why: Compares patient volume, wait time, and satisfaction between
-- admitted and non-admitted patients.
-- ============================================================
SELECT
    Admission_Status,
    COUNT(*) AS Patient_Count,
    ROUND(AVG(Wait_Time), 2) AS Avg_Wait_Time,
    ROUND(AVG(Satisfaction_Score), 2) AS Avg_Satisfaction
FROM patient_flow
GROUP BY Admission_Status;


-- ============================================================
-- Q3: Monthly Patient Volume & Wait Time Trend
-- Why: Shows seasonality and peak congestion months across the year
-- by extracting YYYY-MM from the text date field.
-- ============================================================
SELECT
    printf('%s-%02d',
           substr(Admission_Date, length(Admission_Date)-3, 4),
           CAST(substr(Admission_Date, 1, instr(Admission_Date,'/')-1) AS INTEGER)
    ) AS Month,
    COUNT(*) AS Total_Patients,
    ROUND(AVG(Wait_Time), 2) AS Avg_Wait_Time
FROM patient_flow
GROUP BY Month
ORDER BY Month;


-- ============================================================
-- Q4: Data Quality & Date Range Check
-- Why: Validates total records, date coverage, and counts missing
-- satisfaction scores before reporting KPIs.
-- ============================================================
SELECT
    MIN(Admission_Date) AS First_Record,
    MAX(Admission_Date) AS Last_Record,
    COUNT(*) AS Total_Rows,
    SUM(CASE WHEN Satisfaction_Score IS NULL THEN 1 ELSE 0 END) AS Missing_Satisfaction
FROM patient_flow;


-- ============================================================
-- Q5: Demographics - Wait Time & Satisfaction by Gender & Age Group
-- Why: Identifies whether certain age groups or genders experience
-- longer waits or lower satisfaction.
-- ============================================================
SELECT
    Gender,
    CASE
        WHEN Age < 18 THEN 'Under 18'
        WHEN Age BETWEEN 18 AND 35 THEN '18-35'
        WHEN Age BETWEEN 36 AND 55 THEN '36-55'
        WHEN Age BETWEEN 56 AND 75 THEN '56-75'
        ELSE '76+'
    END AS Age_Group,
    COUNT(*) AS Patients,
    ROUND(AVG(Wait_Time), 2) AS Avg_Wait_Time,
    ROUND(AVG(Satisfaction_Score), 2) AS Avg_Satisfaction
FROM patient_flow
GROUP BY Gender, Age_Group
ORDER BY Gender, Age_Group;


-- ============================================================
-- Q6: High-Volume + High-Wait Departments (CTE + HAVING logic)
-- Why: Uses a Common Table Expression (CTE) to isolate departments
-- with 100+ patients and average wait > 35 minutes for targeted action.
-- ============================================================
WITH dept_stats AS (
    SELECT
        Department_Referral,
        COUNT(*) AS Total_Patients,
        ROUND(AVG(Wait_Time), 2) AS Avg_Wait_Time,
        ROUND(AVG(Satisfaction_Score), 2) AS Avg_Satisfaction
    FROM patient_flow
    GROUP BY Department_Referral
)
SELECT *
FROM dept_stats
WHERE Total_Patients >= 100
  AND Avg_Wait_Time > 35
ORDER BY Avg_Wait_Time DESC;


-- ============================================================
-- PART 2: APPOINTMENTS & NO-SHOWS ANALYSIS
-- ============================================================

-- ============================================================
-- Q6B: Clean View for Appointments Dataset
-- Why: Renames raw columns c1-c14, sets data types, and removes header row.
-- ============================================================
CREATE VIEW appointments_clean AS
SELECT
    c1 AS Patient_ID,
    c2 AS Appointment_ID,
    c3 AS Gender,
    c4 AS Scheduled_Day,
    c5 AS Appointment_Day,
    CAST(c6 AS INTEGER) AS Age,
    c7 AS Neighbourhood,
    CAST(c8 AS INTEGER) AS Scholarship,
    CAST(c9 AS INTEGER) AS Hypertension,
    CAST(c10 AS INTEGER) AS Diabetes,
    CAST(c11 AS INTEGER) AS Alcoholism,
    CAST(c12 AS INTEGER) AS Handicap,
    CAST(c13 AS INTEGER) AS SMS_Received,
    c14 AS No_Show
FROM KaggleV2May2016
WHERE c1 <> 'PatientId' AND c1 IS NOT NULL;


-- ============================================================
-- Q7: Overall Appointment & No-Show Summary
-- Why: Calculates total appointments, attended count, no-shows,
-- and overall no-show rate percentage.
-- ============================================================
SELECT
    COUNT(*) AS Total_Appointments,
    SUM(CASE WHEN No_Show = 'Yes' THEN 1 ELSE 0 END) AS No_Shows,
    SUM(CASE WHEN No_Show = 'No' THEN 1 ELSE 0 END) AS Attended,
    ROUND(100.0 * SUM(CASE WHEN No_Show = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS No_Show_Rate_Pct
FROM appointments_clean
WHERE No_Show IN ('Yes', 'No');


-- ============================================================
-- Q8: Monthly Appointments vs No-Shows Trend
-- Why: Extracts YYYY-MM from Appointment_Day to analyze monthly
-- volume and no-show rate trends.
-- ============================================================
SELECT
    substr(Appointment_Day, 1, 7) AS Month,
    COUNT(*) AS Total_Appointments,
    SUM(CASE WHEN No_Show = 'Yes' THEN 1 ELSE 0 END) AS No_Shows,
    ROUND(100.0 * SUM(CASE WHEN No_Show = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS No_Show_Rate_Pct
FROM appointments_clean
WHERE No_Show IN ('Yes', 'No')
GROUP BY Month
ORDER BY Month;


-- ============================================================
-- Q9: No-Show Rate by SMS Reminder & Age Group
-- Why: Checks whether SMS reminders reduce no-shows and segments
-- no-show rate by age brackets.
-- ============================================================
SELECT
    SMS_Received,
    CASE
        WHEN Age < 18 THEN 'Under 18'
        WHEN Age BETWEEN 18 AND 35 THEN '18-35'
        WHEN Age BETWEEN 36 AND 55 THEN '36-55'
        WHEN Age BETWEEN 56 AND 75 THEN '56-75'
        ELSE '76+'
    END AS Age_Group,
    COUNT(*) AS Total_Appointments,
    ROUND(100.0 * SUM(CASE WHEN No_Show = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS No_Show_Rate_Pct
FROM appointments_clean
WHERE No_Show IN ('Yes', 'No')
GROUP BY SMS_Received, Age_Group
ORDER BY SMS_Received, Age_Group;


-- ============================================================
-- Q10: No-Show Rate by Neighbourhood (min 500 appointments)
-- Why: Identifies geographic hotspots with high no-show rates,
-- filtering out small samples using HAVING COUNT(*) >= 500.
-- ============================================================
SELECT
    Neighbourhood,
    COUNT(*) AS Total_Appointments,
    SUM(CASE WHEN No_Show = 'Yes' THEN 1 ELSE 0 END) AS No_Shows,
    ROUND(100.0 * SUM(CASE WHEN No_Show = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS No_Show_Rate_Pct
FROM appointments_clean
WHERE No_Show IN ('Yes', 'No')
GROUP BY Neighbourhood
HAVING COUNT(*) >= 500
ORDER BY No_Show_Rate_Pct DESC;


-- ============================================================
-- PART 3: BED OCCUPANCY & CAPACITY ANALYSIS
-- ============================================================

-- ============================================================
-- Q10B: Clean View for Bed Occupancy Dataset
-- Why: Renames raw imported columns c1-c8 and casts numeric fields.
-- ============================================================
CREATE VIEW bed_occupancy_clean AS
SELECT
    c1 AS Occupancy_Date,
    CAST(c2 AS INTEGER) AS Occupancy,
    CAST(c3 AS INTEGER) AS Day_of_Week,
    CAST(c4 AS INTEGER) AS Month,
    CAST(c5 AS INTEGER) AS Year,
    CAST(c6 AS INTEGER) AS Holiday,
    CAST(c7 AS INTEGER) AS Prev_Occupancy,
    CAST(c8 AS INTEGER) AS Prev_2_Occupancy
FROM bed_occupancy
WHERE c1 <> 'Date' AND c1 IS NOT NULL;


-- ============================================================
-- Q11: Overall Bed Occupancy Summary (Avg, Peak, Low, Holiday Split)
-- Why: Summarizes overall capacity utilization and compares
-- average occupancy on holidays vs non-holidays.
-- ============================================================
SELECT
    COUNT(*) AS Total_Days,
    ROUND(AVG(Occupancy), 2) AS Avg_Occupancy,
    MAX(Occupancy) AS Peak_Occupancy,
    MIN(Occupancy) AS Low_Occupancy,
    ROUND(AVG(CASE WHEN Holiday = 1 THEN Occupancy END), 2) AS Avg_Holiday_Occupancy,
    ROUND(AVG(CASE WHEN Holiday = 0 THEN Occupancy END), 2) AS Avg_Non_Holiday_Occupancy
FROM bed_occupancy_clean;


-- ============================================================
-- Q12: Monthly Bed Occupancy Trend
-- Why: Aggregates average, peak, and minimum bed occupancy by
-- year and month to track capacity pressure over time.
-- ============================================================
SELECT
    Year,
    Month,
    COUNT(*) AS Days_Recorded,
    ROUND(AVG(Occupancy), 2) AS Avg_Occupancy,
    MAX(Occupancy) AS Peak_Occupancy,
    MIN(Occupancy) AS Low_Occupancy
FROM bed_occupancy_clean
GROUP BY Year, Month
ORDER BY Year, Month;


-- ============================================================
-- Q13: Largest Daily Surges in Bed Occupancy
-- Why: Computes day-over-day occupancy increase and lists the
-- top 10 highest daily surges for capacity crisis planning.
-- ============================================================
SELECT
    Occupancy_Date,
    Occupancy,
    Prev_Occupancy,
    (Occupancy - Prev_Occupancy) AS Daily_Change,
    Holiday
FROM bed_occupancy_clean
WHERE (Occupancy - Prev_Occupancy) > 0
ORDER BY Daily_Change DESC
LIMIT 10;