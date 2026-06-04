-- ================================================================
--  Employee & Payroll Management System
--  File : queries.sql  —  Important analytical queries
-- ================================================================
USE payroll_db;

-- 1. All active employees with department & designation
SELECT * FROM vw_employee_profile WHERE status = 'ACTIVE';

-- 2. Department-wise headcount & avg salary
SELECT * FROM vw_dept_summary;

-- 3. Top 3 highest paid employees
SELECT full_name, dept_name, net_salary FROM vw_salary_summary ORDER BY net_salary DESC LIMIT 3;

-- 4. Employees who were absent more than 2 days in Sep 2024
SELECT e.emp_code, CONCAT(e.first_name,' ',e.last_name) AS name,
       COUNT(*) AS absent_days
FROM attendance a JOIN employees e ON a.emp_id = e.emp_id
WHERE a.status = 'ABSENT' AND MONTH(a.work_date)=9 AND YEAR(a.work_date)=2024
GROUP BY e.emp_id HAVING absent_days > 1;

-- 5. Employees with pending leaves
SELECT e.emp_code, CONCAT(e.first_name,' ',e.last_name) AS name,
       l.leave_type, l.from_date, l.to_date, l.total_days
FROM leaves l JOIN employees e ON l.emp_id = e.emp_id
WHERE l.status = 'PENDING';

-- 6. Total payroll cost per department (Aug 2024)
SELECT d.dept_name,
       COUNT(p.emp_id)       AS employees_paid,
       SUM(p.net_salary)     AS total_payout
FROM payroll p
JOIN employees e ON p.emp_id = e.emp_id
JOIN departments d ON e.dept_id = d.dept_id
WHERE p.pay_month=8 AND p.pay_year=2024
GROUP BY d.dept_name ORDER BY total_payout DESC;

-- 7. Employees who received a bonus this year
SELECT e.emp_code, CONCAT(e.first_name,' ',e.last_name) AS name,
       b.bonus_type, b.amount, b.bonus_date
FROM bonuses b JOIN employees e ON b.emp_id = e.emp_id
WHERE YEAR(b.bonus_date) = 2024;

-- 8. Employees under a specific manager (Arjun Mehta - emp_id=1)
SELECT emp_code, CONCAT(first_name,' ',last_name) AS name, status
FROM employees WHERE manager_id = 1;

-- 9. Overdue/unpaid payroll
SELECT * FROM vw_payroll_report WHERE payment_status != 'PAID';

-- 10. Employee tenure > 2 years (loyalty check)
SELECT emp_code, full_name, dept_name, years_of_service
FROM vw_employee_profile
WHERE years_of_service >= 2 ORDER BY years_of_service DESC;
