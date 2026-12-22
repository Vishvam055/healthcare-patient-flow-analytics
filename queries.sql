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