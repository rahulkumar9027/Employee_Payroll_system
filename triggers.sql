-- ================================================================
--  Employee & Payroll Management System
--  File : triggers.sql
-- ================================================================
USE payroll_db;
DELIMITER $$

-- ----------------------------------------------------------------
-- TRIGGER 1: Auto-update available_copies on book issue (attendance guard)
--   Here: prevent marking attendance for inactive employees
-- ----------------------------------------------------------------
CREATE TRIGGER trg_before_attendance_insert
BEFORE INSERT ON attendance
FOR EACH ROW
BEGIN
    DECLARE v_status VARCHAR(20);
    SELECT status INTO v_status FROM employees WHERE emp_id = NEW.emp_id;
    IF v_status != 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot mark attendance for inactive employee.';
    END IF;
END$$

-- ----------------------------------------------------------------
-- TRIGGER 2: Auto-calculate fine when payroll net_salary goes negative
--   (guard: net_salary must be >= 0)
-- ----------------------------------------------------------------
CREATE TRIGGER trg_before_payroll_insert
BEFORE INSERT ON payroll
FOR EACH ROW
BEGIN
    IF NEW.net_salary < 0 THEN
        SET NEW.net_salary = 0;
    END IF;
END$$

-- ----------------------------------------------------------------
-- TRIGGER 3: When a bonus is added, log it into payroll deduction offset
--   Here: update payroll net_salary for that month if payroll exists
-- ----------------------------------------------------------------
CREATE TRIGGER trg_after_bonus_insert
AFTER INSERT ON bonuses
FOR EACH ROW
BEGIN
    UPDATE payroll
    SET net_salary = net_salary + NEW.amount
    WHERE emp_id   = NEW.emp_id
      AND pay_month = MONTH(NEW.bonus_date)
      AND pay_year  = YEAR(NEW.bonus_date);
END$$

-- ----------------------------------------------------------------
-- TRIGGER 4: Prevent salary_structure basic_salary from being set
--   below the designation's min_salary
-- ----------------------------------------------------------------
CREATE TRIGGER trg_before_salary_insert
BEFORE INSERT ON salary_structure
FOR EACH ROW
BEGIN
    DECLARE v_min DECIMAL(12,2);
    SELECT dg.min_salary INTO v_min
    FROM employees e
    JOIN designations dg ON e.designation_id = dg.designation_id
    WHERE e.emp_id = NEW.emp_id;

    IF NEW.basic_salary < v_min THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Basic salary is below the minimum for this designation.';
    END IF;
END$$

-- ----------------------------------------------------------------
-- TRIGGER 5: Audit — log employee status changes  
--   (requires an audit table)
-- ----------------------------------------------------------------
CREATE TABLE IF NOT EXISTS employee_audit_log (
    log_id      INT AUTO_INCREMENT PRIMARY KEY,
    emp_id      INT,
    old_status  VARCHAR(30),
    new_status  VARCHAR(30),
    changed_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TRIGGER trg_after_employee_status_update
AFTER UPDATE ON employees
FOR EACH ROW
BEGIN
    IF OLD.status != NEW.status THEN
        INSERT INTO employee_audit_log (emp_id, old_status, new_status)
        VALUES (OLD.emp_id, OLD.status, NEW.status);
    END IF;
END$$

DELIMITER ;
