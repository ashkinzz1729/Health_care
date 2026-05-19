# Project 1: Healthcare Operations Analysis

## Business Problem
A multi-specialty hospital wants to analyse its operations data to reduce patient wait times,
understand revenue patterns across departments, and identify high-performing doctors.
This project answers 10 key operational questions using SQL.

## Dataset Overview

| Table | Description | Rows |
|-------|-------------|------|
| `departments` | Hospital departments (Cardiology, Ortho, etc.) | 5 |
| `doctors` | Doctor details with department linkage | 8 |
| `patients` | Patient demographics and contact info | 12 |
| `appointments` | Scheduled vs actual visit times, status | 16 |
| `billing` | Bill-wise charges, payment mode, status | 14 |

## SQL Concepts Used
- `DATE_PART`, `AGE`, `EXTRACT` — for age and wait time calculations
- `CASE WHEN` — for age group categorisation and status flags
- `MULTI-TABLE JOINs` — linking 4 tables in a single query
- `GROUP BY` + `HAVING` — for aggregated filtering
- `TO_CHAR` — for monthly date formatting
- `ROUND`, `AVG`, `SUM`, `COUNT` — aggregate functions

## Key Business Questions Answered
1. Average patient wait time per doctor (minutes)
2. Total revenue breakdown by department
3. Patient distribution by age group (Below 18, 18–35, 36–55, Above 55)
4. Appointment completion rate per doctor (%)
5. Revenue by payment mode (Cash, UPI, Card, Insurance)
6. Patients with repeat visits and their total spend
7. Monthly revenue trend
8. Department-wise average bill amount
9. Pending and partial payment list with doctor details
10. Top 3 busiest doctors by completed appointments

## Sample Query and Output

**Q1 — Average wait time per doctor:**
```sql
SELECT
    d.doctor_name,
    dep.dept_name,
    ROUND(AVG(EXTRACT(EPOCH FROM (a.actual_time - a.scheduled_time))/60)::NUMERIC, 2) AS avg_wait_minutes
FROM appointments a
JOIN doctors d ON a.doctor_id = d.doctor_id
JOIN departments dep ON d.dept_id = dep.dept_id
WHERE a.status = 'Completed' AND a.actual_time IS NOT NULL
GROUP BY d.doctor_name, dep.dept_name
ORDER BY avg_wait_minutes DESC;
```

**Output:**
| doctor_name | dept_name | avg_wait_minutes |
|---|---|---|
| Dr. Ananya Singh | Neurology | 42.50 |
| Dr. Arjun Mehta | Cardiology | 38.33 |
| Dr. Suresh Kumar | General Medicine | 30.00 |
| Dr. Priya Rao | Orthopedics | 25.00 |

## How to Run
1. Open pgAdmin or DBeaver → connect to your PostgreSQL server
2. Create a new database: `CREATE DATABASE healthcare_db;`
3. Open and run `schema.sql` — creates all tables and inserts data
4. Open and run `queries.sql` — executes all 10 analysis queries
5. Each query has a comment above it explaining what it does

## Tools
- PostgreSQL 14+
- pgAdmin 4 / DBeaver
