-- ============================================================
-- PROJECT 1: Healthcare Operations Analysis
-- Queries File — 10 Business Questions
-- Tool: PostgreSQL 14+
-- ============================================================


-- Q1: What is the average patient wait time (in minutes) per doctor?
--     (Wait time = actual_time - scheduled_time for Completed appointments)
SELECT
    d.doctor_name,
    dep.dept_name,
    COUNT(a.appt_id)                                            AS total_appointments,
    ROUND(
        AVG(
            EXTRACT(EPOCH FROM (a.actual_time - a.scheduled_time)) / 60
        )::NUMERIC, 2
    )                                                           AS avg_wait_minutes
FROM appointments a
JOIN doctors d   ON a.doctor_id  = d.doctor_id
JOIN departments dep ON d.dept_id = dep.dept_id
WHERE a.status = 'Completed'
  AND a.actual_time IS NOT NULL
GROUP BY d.doctor_name, dep.dept_name
ORDER BY avg_wait_minutes DESC;


-- Q2: What is the total revenue generated per department?
SELECT
    dep.dept_name,
    COUNT(b.bill_id)                    AS total_bills,
    SUM(b.consultation_fee)             AS total_consultation,
    SUM(b.medicine_cost)                AS total_medicine,
    SUM(b.lab_charges)                  AS total_lab,
    SUM(b.total_amount)                 AS total_revenue
FROM billing b
JOIN appointments a  ON b.appt_id    = a.appt_id
JOIN doctors d       ON a.doctor_id  = d.doctor_id
JOIN departments dep ON d.dept_id    = dep.dept_id
GROUP BY dep.dept_name
ORDER BY total_revenue DESC;


-- Q3: Categorise patients by age group and count them
--     (Age = current year - birth year)
SELECT
    CASE
        WHEN DATE_PART('year', AGE(dob)) < 18              THEN 'Below 18'
        WHEN DATE_PART('year', AGE(dob)) BETWEEN 18 AND 35 THEN '18-35'
        WHEN DATE_PART('year', AGE(dob)) BETWEEN 36 AND 55 THEN '36-55'
        ELSE 'Above 55'
    END                             AS age_group,
    COUNT(*)                        AS patient_count
FROM patients
GROUP BY age_group
ORDER BY patient_count DESC;


-- Q4: What is the appointment completion rate per doctor?
SELECT
    d.doctor_name,
    COUNT(a.appt_id)                                        AS total_scheduled,
    SUM(CASE WHEN a.status = 'Completed' THEN 1 ELSE 0 END) AS completed,
    SUM(CASE WHEN a.status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled,
    SUM(CASE WHEN a.status = 'No-Show'   THEN 1 ELSE 0 END) AS no_show,
    ROUND(
        100.0 * SUM(CASE WHEN a.status = 'Completed' THEN 1 ELSE 0 END)
        / COUNT(a.appt_id), 2
    )                                                       AS completion_pct
FROM appointments a
JOIN doctors d ON a.doctor_id = d.doctor_id
GROUP BY d.doctor_name
ORDER BY completion_pct DESC;


-- Q5: Which payment mode is most used, and what revenue does each bring?
SELECT
    payment_mode,
    COUNT(*)            AS transaction_count,
    SUM(total_amount)   AS total_revenue,
    ROUND(AVG(total_amount), 2) AS avg_bill_amount
FROM billing
WHERE payment_status = 'Paid'
GROUP BY payment_mode
ORDER BY total_revenue DESC;


-- Q6: Find patients who visited more than once and their total spend
SELECT
    p.patient_name,
    COUNT(a.appt_id)        AS total_visits,
    SUM(b.total_amount)     AS total_spend
FROM patients p
JOIN appointments a ON p.patient_id = a.patient_id
JOIN billing b      ON b.patient_id = p.patient_id AND b.appt_id = a.appt_id
WHERE a.status = 'Completed'
GROUP BY p.patient_name
HAVING COUNT(a.appt_id) > 1
ORDER BY total_visits DESC;


-- Q7: Monthly revenue trend — how does revenue change month over month?
SELECT
    TO_CHAR(bill_date, 'YYYY-MM')  AS month,
    COUNT(bill_id)                 AS bills_count,
    SUM(total_amount)              AS monthly_revenue
FROM billing
GROUP BY TO_CHAR(bill_date, 'YYYY-MM')
ORDER BY month;


-- Q8: Which department has the highest average bill amount?
SELECT
    dep.dept_name,
    ROUND(AVG(b.total_amount), 2)   AS avg_bill_amount,
    ROUND(AVG(b.lab_charges), 2)    AS avg_lab_charges,
    ROUND(AVG(b.medicine_cost), 2)  AS avg_medicine_cost
FROM billing b
JOIN appointments a  ON b.appt_id   = a.appt_id
JOIN doctors d       ON a.doctor_id = d.doctor_id
JOIN departments dep ON d.dept_id   = dep.dept_id
GROUP BY dep.dept_name
ORDER BY avg_bill_amount DESC;


-- Q9: List all pending/partial payments with patient and doctor details
SELECT
    p.patient_name,
    d.doctor_name,
    dep.dept_name,
    b.bill_date,
    b.total_amount,
    b.payment_status,
    b.payment_mode
FROM billing b
JOIN patients p     ON b.patient_id = p.patient_id
JOIN appointments a ON b.appt_id    = a.appt_id
JOIN doctors d      ON a.doctor_id  = d.doctor_id
JOIN departments dep ON d.dept_id   = dep.dept_id
WHERE b.payment_status IN ('Pending', 'Partial')
ORDER BY b.bill_date;


-- Q10: Top 3 busiest doctors by number of completed appointments this year
SELECT
    d.doctor_name,
    dep.dept_name,
    COUNT(a.appt_id) AS completed_appointments
FROM appointments a
JOIN doctors d      ON a.doctor_id = d.doctor_id
JOIN departments dep ON d.dept_id  = dep.dept_id
WHERE a.status = 'Completed'
  AND EXTRACT(YEAR FROM a.appt_date) = EXTRACT(YEAR FROM CURRENT_DATE)
GROUP BY d.doctor_name, dep.dept_name
ORDER BY completed_appointments DESC
LIMIT 3;
