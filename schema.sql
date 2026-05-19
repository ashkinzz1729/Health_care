-- ============================================================
-- PROJECT 1: Healthcare Operations Analysis
-- Schema + Sample Data
-- Tool: PostgreSQL 14+
-- ============================================================

-- Drop tables if they exist (for clean re-run)
DROP TABLE IF EXISTS billing CASCADE;
DROP TABLE IF EXISTS appointments CASCADE;
DROP TABLE IF EXISTS doctors CASCADE;
DROP TABLE IF EXISTS patients CASCADE;
DROP TABLE IF EXISTS departments CASCADE;

-- ------------------------------------------------------------
-- TABLE 1: departments
-- ------------------------------------------------------------
CREATE TABLE departments (
    dept_id     SERIAL PRIMARY KEY,
    dept_name   VARCHAR(100) NOT NULL,
    floor_no    INT
);

INSERT INTO departments (dept_name, floor_no) VALUES
('Cardiology',      2),
('Orthopedics',     3),
('General Medicine',1),
('Neurology',       4),
('Pediatrics',      1);

-- ------------------------------------------------------------
-- TABLE 2: doctors
-- ------------------------------------------------------------
CREATE TABLE doctors (
    doctor_id       SERIAL PRIMARY KEY,
    doctor_name     VARCHAR(100) NOT NULL,
    dept_id         INT REFERENCES departments(dept_id),
    experience_yrs  INT,
    qualification   VARCHAR(50)
);

INSERT INTO doctors (doctor_name, dept_id, experience_yrs, qualification) VALUES
('Dr. Arjun Mehta',     1, 15, 'MD Cardiology'),
('Dr. Priya Rao',       2, 10, 'MS Orthopedics'),
('Dr. Suresh Kumar',    3, 8,  'MBBS, MD'),
('Dr. Ananya Singh',    4, 12, 'DM Neurology'),
('Dr. Ramesh Pillai',   5, 6,  'MD Pediatrics'),
('Dr. Kavitha Nair',    1, 9,  'MD Cardiology'),
('Dr. Venkat Sharma',   3, 14, 'MBBS, MD'),
('Dr. Lakshmi Reddy',   2, 7,  'MS Orthopedics');

-- ------------------------------------------------------------
-- TABLE 3: patients
-- ------------------------------------------------------------
CREATE TABLE patients (
    patient_id      SERIAL PRIMARY KEY,
    patient_name    VARCHAR(100) NOT NULL,
    dob             DATE,
    gender          VARCHAR(10),
    city            VARCHAR(50),
    contact         VARCHAR(15)
);

INSERT INTO patients (patient_name, dob, gender, city, contact) VALUES
('Ravi Teja',       '1985-04-12', 'Male',   'Hyderabad',  '9876543210'),
('Suma Latha',      '1992-07-23', 'Female', 'Vijayawada', '9876543211'),
('Mohan Das',       '1978-11-05', 'Male',   'Chennai',    '9876543212'),
('Deepika Rao',     '2000-01-30', 'Female', 'Bangalore',  '9876543213'),
('Harish Babu',     '1965-09-18', 'Male',   'Hyderabad',  '9876543214'),
('Nandini Patel',   '1995-03-07', 'Female', 'Mumbai',     '9876543215'),
('Sai Krishna',     '1988-06-14', 'Male',   'Pune',       '9876543216'),
('Anita Sharma',    '2005-12-25', 'Female', 'Delhi',      '9876543217'),
('Rajesh Gupta',    '1972-08-09', 'Male',   'Hyderabad',  '9876543218'),
('Meera Iyer',      '1999-05-19', 'Female', 'Chennai',    '9876543219'),
('Kiran Kumar',     '1983-02-28', 'Male',   'Vizag',      '9876543220'),
('Pooja Mishra',    '1997-10-11', 'Female', 'Hyderabad',  '9876543221');

-- ------------------------------------------------------------
-- TABLE 4: appointments
-- ------------------------------------------------------------
CREATE TABLE appointments (
    appt_id         SERIAL PRIMARY KEY,
    patient_id      INT REFERENCES patients(patient_id),
    doctor_id       INT REFERENCES doctors(doctor_id),
    appt_date       DATE,
    scheduled_time  TIME,
    actual_time     TIME,
    status          VARCHAR(20),   -- Completed, Cancelled, No-Show
    diagnosis       VARCHAR(200)
);

INSERT INTO appointments (patient_id, doctor_id, appt_date, scheduled_time, actual_time, status, diagnosis) VALUES
(1,  1, '2024-01-10', '09:00', '09:25', 'Completed',  'Hypertension'),
(2,  2, '2024-01-11', '10:00', '10:15', 'Completed',  'Knee Pain'),
(3,  3, '2024-01-12', '11:00', '11:45', 'Completed',  'Fever and Cold'),
(4,  4, '2024-01-13', '09:30', '09:30', 'Completed',  'Migraine'),
(5,  1, '2024-01-14', '08:00', '08:40', 'Completed',  'Chest Pain'),
(6,  5, '2024-01-15', '14:00', NULL,    'No-Show',    NULL),
(7,  6, '2024-01-16', '10:30', '10:50', 'Completed',  'Arrhythmia'),
(8,  7, '2024-01-17', '11:00', '11:10', 'Completed',  'Viral Infection'),
(9,  2, '2024-01-18', '09:00', '09:30', 'Completed',  'Shoulder Pain'),
(10, 3, '2024-01-19', '15:00', NULL,    'Cancelled',  NULL),
(11, 4, '2024-01-20', '10:00', '10:55', 'Completed',  'Epilepsy Review'),
(12, 8, '2024-01-21', '13:00', '13:20', 'Completed',  'Fracture Follow-up'),
(1,  6, '2024-02-01', '09:00', '09:35', 'Completed',  'BP Follow-up'),
(3,  7, '2024-02-05', '11:00', '11:30', 'Completed',  'Diabetes Check'),
(5,  1, '2024-02-10', '08:00', '08:50', 'Completed',  'ECG Review'),
(9,  2, '2024-02-15', '09:00', '09:45', 'Completed',  'Post-op Review');

-- ------------------------------------------------------------
-- TABLE 5: billing
-- ------------------------------------------------------------
CREATE TABLE billing (
    bill_id         SERIAL PRIMARY KEY,
    appt_id         INT REFERENCES appointments(appt_id),
    patient_id      INT REFERENCES patients(patient_id),
    bill_date       DATE,
    consultation_fee NUMERIC(10,2),
    medicine_cost   NUMERIC(10,2),
    lab_charges     NUMERIC(10,2),
    total_amount    NUMERIC(10,2),
    payment_mode    VARCHAR(30),   -- Cash, Card, UPI, Insurance
    payment_status  VARCHAR(20)    -- Paid, Pending, Partial
);

INSERT INTO billing (appt_id, patient_id, bill_date, consultation_fee, medicine_cost, lab_charges, total_amount, payment_mode, payment_status) VALUES
(1,  1,  '2024-01-10', 800,  350,  500,  1650,  'UPI',      'Paid'),
(2,  2,  '2024-01-11', 900,  200,  800,  1900,  'Card',     'Paid'),
(3,  3,  '2024-01-12', 500,  150,  0,    650,   'Cash',     'Paid'),
(4,  4,  '2024-01-13', 1200, 500,  1500, 3200,  'Insurance','Paid'),
(5,  5,  '2024-01-14', 800,  600,  1200, 2600,  'Card',     'Paid'),
(7,  7,  '2024-01-16', 800,  400,  900,  2100,  'UPI',      'Paid'),
(8,  8,  '2024-01-17', 500,  100,  0,    600,   'Cash',     'Paid'),
(9,  9,  '2024-01-18', 900,  250,  600,  1750,  'UPI',      'Paid'),
(11, 11, '2024-01-20', 1200, 700,  800,  2700,  'Insurance','Partial'),
(12, 12, '2024-01-21', 900,  300,  400,  1600,  'Card',     'Paid'),
(13, 1,  '2024-02-01', 800,  200,  0,    1000,  'UPI',      'Paid'),
(14, 3,  '2024-02-05', 500,  400,  700,  1600,  'Cash',     'Pending'),
(15, 5,  '2024-02-10', 800,  350,  1100, 2250,  'Insurance','Paid'),
(16, 9,  '2024-02-15', 900,  150,  500,  1550,  'Card',     'Paid');
