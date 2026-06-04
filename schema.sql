-- ================================================================
--  Employee & Payroll Management System
--  Author  : Rahul Sharma
--  Database: MySQL 8.0+
--  File    : schema.sql  —  All table definitions
-- ================================================================

CREATE DATABASE IF NOT EXISTS payroll_db;
USE payroll_db;

-- ----------------------------------------------------------------
-- 1. DEPARTMENTS
-- ----------------------------------------------------------------
CREATE TABLE departments (
    dept_id     INT AUTO_INCREMENT PRIMARY KEY,
    dept_name   VARCHAR(100) NOT NULL UNIQUE,
    location    VARCHAR(100),
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ----------------------------------------------------------------
-- 2. DESIGNATIONS / JOB ROLES
-- ----------------------------------------------------------------
CREATE TABLE designations (
    designation_id   INT AUTO_INCREMENT PRIMARY KEY,
    title            VARCHAR(100) NOT NULL,
    min_salary       DECIMAL(12,2) NOT NULL,
    max_salary       DECIMAL(12,2) NOT NULL
);

-- ----------------------------------------------------------------
-- 3. EMPLOYEES
-- ----------------------------------------------------------------
CREATE TABLE employees (
    emp_id          INT AUTO_INCREMENT PRIMARY KEY,
    emp_code        VARCHAR(20) NOT NULL UNIQUE,          -- e.g. EMP001
    first_name      VARCHAR(60) NOT NULL,
    last_name       VARCHAR(60) NOT NULL,
    email           VARCHAR(150) NOT NULL UNIQUE,
    phone           VARCHAR(15),
    gender          ENUM('MALE','FEMALE','OTHER'),
    dob             DATE,
    hire_date       DATE NOT NULL,
    dept_id         INT NOT NULL,
    designation_id  INT NOT NULL,
    manager_id      INT,                                  -- self-referencing FK
    employment_type ENUM('FULL_TIME','PART_TIME','CONTRACT') DEFAULT 'FULL_TIME',
    status          ENUM('ACTIVE','RESIGNED','TERMINATED','ON_LEAVE') DEFAULT 'ACTIVE',
    CONSTRAINT fk_emp_dept   FOREIGN KEY (dept_id)        REFERENCES departments(dept_id),
    CONSTRAINT fk_emp_desig  FOREIGN KEY (designation_id) REFERENCES designations(designation_id),
    CONSTRAINT fk_emp_mgr    FOREIGN KEY (manager_id)     REFERENCES employees(emp_id)
);

-- ----------------------------------------------------------------
-- 4. SALARY STRUCTURE  (per employee)
-- ----------------------------------------------------------------
CREATE TABLE salary_structure (
    salary_id       INT AUTO_INCREMENT PRIMARY KEY,
    emp_id          INT NOT NULL UNIQUE,
    basic_salary    DECIMAL(12,2) NOT NULL,
    hra             DECIMAL(12,2) DEFAULT 0.00,    -- House Rent Allowance
    da              DECIMAL(12,2) DEFAULT 0.00,    -- Dearness Allowance
    travel_allow    DECIMAL(12,2) DEFAULT 0.00,
    medical_allow   DECIMAL(12,2) DEFAULT 0.00,
    pf_deduction    DECIMAL(12,2) DEFAULT 0.00,    -- Provident Fund
    tax_deduction   DECIMAL(12,2) DEFAULT 0.00,
    effective_from  DATE NOT NULL,
    CONSTRAINT fk_sal_emp FOREIGN KEY (emp_id) REFERENCES employees(emp_id)
);

-- ----------------------------------------------------------------
-- 5. ATTENDANCE
-- ----------------------------------------------------------------
CREATE TABLE attendance (
    attendance_id  INT AUTO_INCREMENT PRIMARY KEY,
    emp_id         INT NOT NULL,
    work_date      DATE NOT NULL,
    check_in       TIME,
    check_out      TIME,
    status         ENUM('PRESENT','ABSENT','HALF_DAY','HOLIDAY','LEAVE') DEFAULT 'PRESENT',
    UNIQUE KEY uq_att (emp_id, work_date),
    CONSTRAINT fk_att_emp FOREIGN KEY (emp_id) REFERENCES employees(emp_id)
);

-- ----------------------------------------------------------------
-- 6. LEAVES
-- ----------------------------------------------------------------
CREATE TABLE leaves (
    leave_id      INT AUTO_INCREMENT PRIMARY KEY,
    emp_id        INT NOT NULL,
    leave_type    ENUM('SICK','CASUAL','EARNED','UNPAID') NOT NULL,
    from_date     DATE NOT NULL,
    to_date       DATE NOT NULL,
    total_days    INT GENERATED ALWAYS AS (DATEDIFF(to_date, from_date) + 1) STORED,
    reason        TEXT,
    status        ENUM('PENDING','APPROVED','REJECTED') DEFAULT 'PENDING',
    applied_on    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_leave_emp FOREIGN KEY (emp_id) REFERENCES employees(emp_id)
);

-- ----------------------------------------------------------------
-- 7. PAYROLL  (monthly payslip record)
-- ----------------------------------------------------------------
CREATE TABLE payroll (
    payroll_id      INT AUTO_INCREMENT PRIMARY KEY,
    emp_id          INT NOT NULL,
    pay_month       TINYINT NOT NULL,               -- 1-12
    pay_year        YEAR    NOT NULL,
    working_days    INT     NOT NULL,
    days_present    INT     NOT NULL,
    gross_salary    DECIMAL(12,2) NOT NULL,
    total_deduction DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    net_salary      DECIMAL(12,2) NOT NULL,
    payment_status  ENUM('PENDING','PAID','ON_HOLD') DEFAULT 'PENDING',
    payment_date    DATE,
    UNIQUE KEY uq_payroll (emp_id, pay_month, pay_year),
    CONSTRAINT fk_payroll_emp FOREIGN KEY (emp_id) REFERENCES employees(emp_id)
);

-- ----------------------------------------------------------------
-- 8. BONUSES
-- ----------------------------------------------------------------
CREATE TABLE bonuses
(
    bonus_id   INT AUTO_INCREMENT PRIMARY KEY,
    emp_id     INT                                                NOT NULL,
    bonus_type ENUM ('PERFORMANCE','FESTIVAL','REFERRAL','OTHER') NOT NULL,
    amount     DECIMAL(12, 2)                                     NOT NULL,
    bonus_date DATE                                               NOT NULL,
    remarks    TEXT,
    CONSTRAINT fk_bonus_emp FOREIGN KEY (emp_id) REFERENCES employees (emp_id)
);


