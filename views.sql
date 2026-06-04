-- ================================================================
--  Employee & Payroll Management System
--  File : views.sql  —  Reusable views for reporting
-- ================================================================
USE payroll_db;

-- ----------------------------------------------------------------
-- VIEW 1: Employee Full Profile (most used in queries)
-- ----------------------------------------------------------------
CREATE OR REPLACE VIEW vw_employee_profile AS
SELECT
    e.emp_id,
    e.emp_code,
    CONCAT(e.first_name, ' ', e.last_name)   AS full_name,
    e.email,
    e.phone,
    e.gender,
    e.hire_date,
    TIMESTAMPDIFF(YEAR, e.hire_date, CURDATE()) AS years_of_service,
    d.dept_name,
    dg.title                                  AS designation,
    CONCAT(m.first_name, ' ', m.last_name)   AS manager_name,
    e.employment_type,
    e.status
FROM employees e
JOIN departments  d  ON e.dept_id        = d.dept_id
JOIN designations dg ON e.designation_id = dg.designation_id
LEFT JOIN employees m ON e.manager_id    = m.emp_id;

-- ----------------------------------------------------------------
-- VIEW 2: Salary Summary per Employee
-- ----------------------------------------------------------------
CREATE OR REPLACE VIEW vw_salary_summary AS
SELECT
    e.emp_id,
    e.emp_code,
    CONCAT(e.first_name, ' ', e.last_name) AS full_name,
    d.dept_name,
    s.basic_salary,
    (s.hra + s.da + s.travel_allow + s.medical_allow)   AS total_allowances,
    (s.pf_deduction + s.tax_deduction)                  AS total_deductions,
    (s.basic_salary + s.hra + s.da + s.travel_allow + s.medical_allow) AS gross_salary,
    (s.basic_salary + s.hra + s.da + s.travel_allow + s.medical_allow
     - s.pf_deduction - s.tax_deduction)                AS net_salary
FROM employees e
JOIN departments     d ON e.dept_id = d.dept_id
JOIN salary_structure s ON e.emp_id = s.emp_id;

-- ----------------------------------------------------------------
-- VIEW 3: Monthly Payroll Report
-- ----------------------------------------------------------------
CREATE OR REPLACE VIEW vw_payroll_report AS
SELECT
    p.payroll_id,
    p.pay_month,
    p.pay_year,
    e.emp_code,
    CONCAT(e.first_name, ' ', e.last_name) AS full_name,
    d.dept_name,
    p.working_days,
    p.days_present,
    (p.working_days - p.days_present)      AS days_absent,
    p.gross_salary,
    p.total_deduction,
    p.net_salary,
    p.payment_status,
    p.payment_date
FROM payroll p
JOIN employees   e ON p.emp_id  = e.emp_id
JOIN departments d ON e.dept_id = d.dept_id;

-- ----------------------------------------------------------------
-- VIEW 4: Department Headcount & Avg Salary
-- ----------------------------------------------------------------
CREATE OR REPLACE VIEW vw_dept_summary AS
SELECT
    d.dept_name,
    COUNT(e.emp_id)            AS total_employees,
    SUM(CASE WHEN e.status = 'ACTIVE' THEN 1 ELSE 0 END) AS active_employees,
    ROUND(AVG(s.basic_salary), 2) AS avg_basic_salary,
    MAX(s.basic_salary)           AS max_salary,
    MIN(s.basic_salary)           AS min_salary
FROM departments d
LEFT JOIN employees      e ON d.dept_id = e.dept_id
LEFT JOIN salary_structure s ON e.emp_id = s.emp_id
GROUP BY d.dept_id, d.dept_name;

-- ----------------------------------------------------------------
-- VIEW 5: Leave Balance Summary
-- ----------------------------------------------------------------
CREATE OR REPLACE VIEW vw_leave_summary AS
SELECT
    e.emp_id,
    CONCAT(e.first_name, ' ', e.last_name) AS full_name,
    l.leave_type,
    COUNT(*)            AS total_applications,
    SUM(l.total_days)   AS total_days_taken,
    SUM(CASE WHEN l.status = 'APPROVED' THEN l.total_days ELSE 0 END) AS approved_days
FROM employees e
JOIN leaves l ON e.emp_id = l.emp_id
GROUP BY e.emp_id, l.leave_type;
