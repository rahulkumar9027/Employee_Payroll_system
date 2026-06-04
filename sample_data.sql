-- ================================================================
--  Employee & Payroll Management System
--  File : sample_data.sql  —  Realistic INSERT statements
-- ================================================================
USE payroll_db;

-- ----------------------------------------------------------------
-- DEPARTMENTS
-- ----------------------------------------------------------------
INSERT INTO departments (dept_name, location) VALUES
('Engineering',       'Bengaluru'),
('Human Resources',   'Mumbai'),
('Finance',           'Mumbai'),
('Sales & Marketing', 'Delhi'),
('Operations',        'Pune');

-- ----------------------------------------------------------------
-- DESIGNATIONS
-- ----------------------------------------------------------------
INSERT INTO designations (title, min_salary, max_salary) VALUES
('Software Engineer',        400000,  900000),
('Senior Software Engineer', 800000, 1600000),
('Tech Lead',               1200000, 2200000),
('HR Executive',             350000,  700000),
('HR Manager',               700000, 1400000),
('Accountant',               350000,  750000),
('Finance Manager',          900000, 1800000),
('Sales Executive',          300000,  600000),
('Operations Analyst',       350000,  800000);

-- ----------------------------------------------------------------
-- EMPLOYEES  (manager_id set in a second pass)
-- ----------------------------------------------------------------
INSERT INTO employees
    (emp_code, first_name, last_name, email, phone, gender, dob, hire_date, dept_id, designation_id, employment_type)
VALUES
('EMP001','Arjun',   'Mehta',   'arjun.mehta@company.com',   '9876543201','MALE',  '1985-03-12','2015-06-01', 1, 3, 'FULL_TIME'),  -- Tech Lead (manager)
('EMP002','Rahul',   'Sharma',  'rahul.sharma@company.com',  '9876543202','MALE',  '1998-07-22','2023-01-15', 1, 1, 'FULL_TIME'),
('EMP003','Priya',   'Singh',   'priya.singh@company.com',   '9876543203','FEMALE','1997-11-05','2022-03-10', 1, 2, 'FULL_TIME'),
('EMP004','Sneha',   'Patel',   'sneha.patel@company.com',   '9876543204','FEMALE','1999-02-18','2023-07-01', 1, 1, 'FULL_TIME'),
('EMP005','Rohan',   'Gupta',   'rohan.gupta@company.com',   '9876543205','MALE',  '1990-09-30','2018-04-15', 2, 5, 'FULL_TIME'),  -- HR Manager
('EMP006','Anjali',  'Verma',   'anjali.verma@company.com',  '9876543206','FEMALE','1995-06-14','2020-08-01', 2, 4, 'FULL_TIME'),
('EMP007','Vikram',  'Joshi',   'vikram.joshi@company.com',  '9876543207','MALE',  '1988-12-01','2016-02-20', 3, 7, 'FULL_TIME'),  -- Finance Manager
('EMP008','Neha',    'Kapoor',  'neha.kapoor@company.com',   '9876543208','FEMALE','1996-04-25','2021-09-10', 3, 6, 'FULL_TIME'),
('EMP009','Karan',   'Malhotra','karan.malhotra@company.com','9876543209','MALE',  '2000-01-11','2024-01-08', 4, 8, 'FULL_TIME'),
('EMP010','Divya',   'Nair',    'divya.nair@company.com',    '9876543210','FEMALE','1993-08-19','2019-05-05', 5, 9, 'FULL_TIME');

-- Set manager_id (EMP001 manages engineers; EMP005 manages HR; EMP007 manages Finance)
UPDATE employees SET manager_id = 1 WHERE emp_id IN (2, 3, 4);
UPDATE employees SET manager_id = 5 WHERE emp_id = 6;
UPDATE employees SET manager_id = 7 WHERE emp_id = 8;

-- ----------------------------------------------------------------
-- SALARY STRUCTURE
-- ----------------------------------------------------------------
INSERT INTO salary_structure (emp_id, basic_salary, hra, da, travel_allow, medical_allow, pf_deduction, tax_deduction, effective_from) VALUES
(1,  150000, 60000, 15000, 5000, 2500, 18000, 22000, '2023-01-01'),
(2,   40000, 16000,  4000, 2000, 1250,  4800,  3000, '2023-01-15'),
(3,   70000, 28000,  7000, 3000, 1250,  8400,  7000, '2022-03-10'),
(4,   42000, 16800,  4200, 2000, 1250,  5040,  3200, '2023-07-01'),
(5,   80000, 32000,  8000, 3500, 2500,  9600,  9500, '2022-01-01'),
(6,   38000, 15200,  3800, 2000, 1250,  4560,  2800, '2020-08-01'),
(7,  110000, 44000, 11000, 4500, 2500, 13200, 15000, '2022-01-01'),
(8,   40000, 16000,  4000, 2000, 1250,  4800,  3000, '2021-09-10'),
(9,   32000, 12800,  3200, 1500, 1250,  3840,  2000, '2024-01-08'),
(10,  45000, 18000,  4500, 2000, 1250,  5400,  4000, '2019-05-05');

-- ----------------------------------------------------------------
-- ATTENDANCE  (September 2024, partial sample)
-- ----------------------------------------------------------------
INSERT INTO attendance (emp_id, work_date, check_in, check_out, status) VALUES
(2, '2024-09-02', '09:05:00', '18:10:00', 'PRESENT'),
(2, '2024-09-03', '09:20:00', '18:00:00', 'PRESENT'),
(2, '2024-09-04', NULL,        NULL,       'ABSENT'),
(2, '2024-09-05', '09:00:00', '13:30:00', 'HALF_DAY'),
(2, '2024-09-06', '09:10:00', '18:05:00', 'PRESENT'),
(3, '2024-09-02', '08:55:00', '18:00:00', 'PRESENT'),
(3, '2024-09-03', '09:00:00', '18:00:00', 'PRESENT'),
(3, '2024-09-04', '09:05:00', '18:00:00', 'PRESENT'),
(3, '2024-09-05', '09:00:00', '18:00:00', 'PRESENT'),
(3, '2024-09-06', NULL,        NULL,       'LEAVE');

-- ----------------------------------------------------------------
-- LEAVES
-- ----------------------------------------------------------------
INSERT INTO leaves (emp_id, leave_type, from_date, to_date, reason, status) VALUES
(2,  'SICK',   '2024-09-04', '2024-09-04', 'Fever',              'APPROVED'),
(3,  'CASUAL', '2024-09-06', '2024-09-06', 'Personal work',      'APPROVED'),
(4,  'EARNED', '2024-09-16', '2024-09-20', 'Family vacation',    'PENDING'),
(9,  'CASUAL', '2024-09-10', '2024-09-11', 'Personal emergency', 'APPROVED');

-- ----------------------------------------------------------------
-- PAYROLL  (August 2024)
-- ----------------------------------------------------------------
INSERT INTO payroll (emp_id, pay_month, pay_year, working_days, days_present, gross_salary, total_deduction, net_salary, payment_status, payment_date) VALUES
(1, 8, 2024, 26, 26, 232500.00, 40000.00, 192500.00, 'PAID', '2024-08-31'),
(2, 8, 2024, 26, 25,  63250.00,  7800.00,  55450.00, 'PAID', '2024-08-31'),
(3, 8, 2024, 26, 26, 109250.00, 15400.00,  93850.00, 'PAID', '2024-08-31'),
(4, 8, 2024, 26, 24,  66250.00,  8240.00,  58010.00, 'PAID', '2024-08-31'),
(5, 8, 2024, 26, 26, 126000.00, 19100.00, 106900.00, 'PAID', '2024-08-31'),
(6, 8, 2024, 26, 26,  60250.00,  7360.00,  52890.00, 'PAID', '2024-08-31'),
(7, 8, 2024, 26, 26, 172000.00, 28200.00, 143800.00, 'PAID', '2024-08-31'),
(8, 8, 2024, 26, 26,  63250.00,  7800.00,  55450.00, 'PAID', '2024-08-31'),
(9, 8, 2024, 26, 24,  49500.00,  5840.00,  43660.00, 'PAID', '2024-08-31'),
(10,8, 2024, 26, 26,  70750.00,  9400.00,  61350.00, 'PAID', '2024-08-31');

-- ----------------------------------------------------------------
-- BONUSES
-- ----------------------------------------------------------------
INSERT INTO bonuses (emp_id, bonus_type, amount, bonus_date, remarks) VALUES
(1, 'PERFORMANCE', 50000.00, '2024-09-15', 'Exceptional project delivery Q2'),
(2, 'FESTIVAL',    10000.00, '2024-10-02', 'Diwali bonus'),
(3, 'PERFORMANCE', 25000.00, '2024-09-15', 'Best performer August'),
(5, 'FESTIVAL',    15000.00, '2024-10-02', 'Diwali bonus'),
(7, 'PERFORMANCE', 40000.00, '2024-09-15', 'Cost savings initiative');
