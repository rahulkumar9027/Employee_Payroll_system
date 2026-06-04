-- ================================================================
--  Employee & Payroll Management System
--  File : stored_procedures.sql
-- ================================================================
USE payroll_db;
DELIMITER $$

-- ----------------------------------------------------------------
-- SP 1: Add New Employee  (full onboarding in one call)
-- ----------------------------------------------------------------
CREATE PROCEDURE sp_add_employee (
    IN  p_first_name      VARCHAR(60),
    IN  p_last_name       VARCHAR(60),
    IN  p_email           VARCHAR(150),
    IN  p_phone           VARCHAR(15),
    IN  p_gender          ENUM('MALE','FEMALE','OTHER'),
    IN  p_dob             DATE,
    IN  p_hire_date       DATE,
    IN  p_dept_id         INT,
    IN  p_designation_id  INT,
    IN  p_manager_id      INT,
    IN  p_basic_salary    DECIMAL(12,2),
    OUT p_new_emp_id      INT,
    OUT p_emp_code        VARCHAR(20)
)
BEGIN
    DECLARE v_count INT;

    -- Auto-generate emp_code
    SELECT COUNT(*) + 1 INTO v_count FROM employees;
    SET p_emp_code = CONCAT('EMP', LPAD(v_count, 3, '0'));

    INSERT INTO employees (emp_code, first_name, last_name, email, phone, gender,
                           dob, hire_date, dept_id, designation_id, manager_id)
    VALUES (p_emp_code, p_first_name, p_last_name, p_email, p_phone, p_gender,
            p_dob, p_hire_date, p_dept_id, p_designation_id, p_manager_id);

    SET p_new_emp_id = LAST_INSERT_ID();

    -- Create default salary structure
    INSERT INTO salary_structure (emp_id, basic_salary, hra, da, pf_deduction, tax_deduction, effective_from)
    VALUES (p_new_emp_id, p_basic_salary,
            p_basic_salary * 0.40,   -- HRA = 40% of basic
            p_basic_salary * 0.10,   -- DA  = 10%
            p_basic_salary * 0.12,   -- PF  = 12%
            p_basic_salary * 0.05,   -- Tax = 5% (simplified)
            p_hire_date);

    SELECT CONCAT('Employee ', p_emp_code, ' created successfully.') AS message;
END$$

-- ----------------------------------------------------------------
-- SP 2: Generate Monthly Payroll  for all active employees
-- ----------------------------------------------------------------
CREATE PROCEDURE sp_generate_payroll (
    IN p_month TINYINT,
    IN p_year  YEAR
)
BEGIN
    DECLARE done       INT DEFAULT 0;
    DECLARE v_emp_id   INT;
    DECLARE v_gross    DECIMAL(12,2);
    DECLARE v_deduct   DECIMAL(12,2);
    DECLARE v_present  INT;
    DECLARE v_workdays INT DEFAULT 26;   -- configurable

    DECLARE cur CURSOR FOR
        SELECT e.emp_id FROM employees e WHERE e.status = 'ACTIVE';
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

    OPEN cur;
    read_loop: LOOP
        FETCH cur INTO v_emp_id;
        IF done THEN LEAVE read_loop; END IF;

        -- Count present days this month from attendance
        SELECT COUNT(*) INTO v_present
        FROM attendance
        WHERE emp_id = v_emp_id
          AND MONTH(work_date) = p_month
          AND YEAR(work_date)  = p_year
          AND status IN ('PRESENT','HALF_DAY');

        -- Fallback: assume full attendance if no records
        IF v_present = 0 THEN SET v_present = v_workdays; END IF;

        -- Calculate gross & deductions from salary_structure
        SELECT
            (basic_salary + hra + da + travel_allow + medical_allow),
            (pf_deduction + tax_deduction)
        INTO v_gross, v_deduct
        FROM salary_structure WHERE emp_id = v_emp_id;

        -- Pro-rate by attendance
        SET v_gross  = ROUND((v_gross  / v_workdays) * v_present, 2);
        SET v_deduct = ROUND((v_deduct / v_workdays) * v_present, 2);

        -- Insert or skip if already generated
        INSERT IGNORE INTO payroll
            (emp_id, pay_month, pay_year, working_days, days_present, gross_salary, total_deduction, net_salary)
        VALUES
            (v_emp_id, p_month, p_year, v_workdays, v_present, v_gross, v_deduct, v_gross - v_deduct);
    END LOOP;
    CLOSE cur;

    SELECT CONCAT('Payroll generated for ', p_month, '/', p_year) AS message;
END$$

-- ----------------------------------------------------------------
-- SP 3: Mark Payroll as Paid
-- ----------------------------------------------------------------
CREATE PROCEDURE sp_mark_payroll_paid (
    IN p_month TINYINT,
    IN p_year  YEAR
)
BEGIN
    UPDATE payroll
    SET payment_status = 'PAID',
        payment_date   = CURDATE()
    WHERE pay_month = p_month
      AND pay_year  = p_year
      AND payment_status = 'PENDING';

    SELECT ROW_COUNT() AS employees_paid;
END$$

-- ----------------------------------------------------------------
-- SP 4: Get Payslip for an Employee
-- ----------------------------------------------------------------
CREATE PROCEDURE sp_get_payslip (
    IN p_emp_id INT,
    IN p_month  TINYINT,
    IN p_year   YEAR
)
BEGIN
    SELECT
        e.emp_code,
        CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
        d.dept_name,
        dg.title     AS designation,
        p.pay_month,
        p.pay_year,
        p.working_days,
        p.days_present,
        s.basic_salary,
        s.hra,
        s.da,
        s.travel_allow,
        s.medical_allow,
        p.gross_salary,
        s.pf_deduction,
        s.tax_deduction,
        p.total_deduction,
        p.net_salary,
        p.payment_status,
        p.payment_date
    FROM payroll p
    JOIN employees       e  ON p.emp_id        = e.emp_id
    JOIN departments     d  ON e.dept_id        = d.dept_id
    JOIN designations    dg ON e.designation_id = dg.designation_id
    JOIN salary_structure s ON e.emp_id         = s.emp_id
    WHERE p.emp_id    = p_emp_id
      AND p.pay_month = p_month
      AND p.pay_year  = p_year;
END$$

DELIMITER ;
