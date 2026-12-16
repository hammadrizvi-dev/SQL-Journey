-- Chapter 4: MySQL 8+ Specific Features (Stored Procedures, UDFs, Isolation Levels, DCL, EXPLAIN TRADITIONAL)

-- 4.11 Stored Procedure with IN / OUT parameters and DELIMITER
DELIMITER //
CREATE PROCEDURE GetDepartmentStatistics(IN input_department_id INT, OUT output_staff_count INT)
BEGIN
    SELECT EmployeeName, Salary FROM Employees WHERE DepartmentID = input_department_id;
    SELECT COUNT(*) INTO output_staff_count FROM Employees WHERE DepartmentID = input_department_id;
END //
DELIMITER ;

-- CALL GetDepartmentStatistics(10, @staff_total);
-- SELECT @staff_total;

-- 4.12 User-Defined Function (inline scalar expression)
DELIMITER //
CREATE FUNCTION CalculateBonus(input_salary DECIMAL(10, 2))
RETURNS DECIMAL(10, 2) DETERMINISTIC
BEGIN
    RETURN input_salary * 0.10;
END //
DELIMITER ;

-- SELECT EmployeeName, Salary, CalculateBonus(Salary) AS Bonus_10_Percent FROM Employees;

-- 4.16 Transaction Isolation Levels
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ; -- MySQL InnoDB default

-- 4.17 Data Control Language (Least-Privilege User Security)
-- CREATE USER 'bi_reader'@'localhost' IDENTIFIED BY 'StrongPass#26';
-- GRANT SELECT, INSERT ON CompanyDB.Employees TO 'bi_reader'@'localhost';
-- REVOKE INSERT ON CompanyDB.Employees FROM 'bi_reader'@'localhost';
-- SHOW GRANTS FOR 'bi_reader'@'localhost';

-- 4.22 Tabular EXPLAIN output in MySQL 8+
-- EXPLAIN FORMAT=TRADITIONAL SELECT EmployeeID, EmployeeName FROM Employees WHERE DepartmentID = 10;
