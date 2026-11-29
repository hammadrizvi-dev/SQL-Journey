-- Module 04 (Batch 3): Interview SQL 50 Capstone — 15 Verified Solutions (SQLite 3.25+ & MySQL 8+ compatible)
-- Run on test.db (seeded from 01-basics-and-joins/sqlite/01_schema_and_seed.sql)

-- 1. Managers with direct report count and average team salary
SELECT m.employee_id AS manager_id,
       m.first_name || ' ' || m.last_name AS manager_name,
       m.salary AS manager_salary,
       COUNT(e.employee_id) AS direct_reports,
       ROUND(AVG(e.salary), 2) AS avg_team_salary
FROM employees m
JOIN employees e ON e.manager_id = m.employee_id
GROUP BY m.employee_id, m.first_name, m.last_name, m.salary
ORDER BY direct_reports DESC, manager_name;

-- 2. Employees earning strictly above the company-wide median salary
WITH ordered_sal AS (
    SELECT employee_id,
           first_name || ' ' || last_name AS employee_name,
           salary,
           ROW_NUMBER() OVER (ORDER BY salary ASC, employee_id ASC) AS rn,
           COUNT(*) OVER () AS total_rows
    FROM employees
),
median_val AS (
    SELECT AVG(salary) AS median_salary
    FROM ordered_sal
    WHERE rn IN ((total_rows + 1) / 2, (total_rows + 2) / 2)
)
SELECT o.employee_id,
       o.employee_name,
       o.salary,
       m.median_salary
FROM ordered_sal o
CROSS JOIN median_val m
WHERE o.salary > m.median_salary
ORDER BY o.salary DESC;

-- 3. Top-2 projects by budget-per-hour burn rate
WITH proj_hours AS (
    SELECT p.project_id,
           p.project_name,
           p.status,
           p.budget,
           SUM(ep.hours_worked) AS total_hours
    FROM projects p
    JOIN employee_projects ep ON ep.project_id = p.project_id
    GROUP BY p.project_id, p.project_name, p.status, p.budget
)
SELECT project_name,
       status,
       budget,
       total_hours,
       ROUND(1.0 * budget / total_hours, 2) AS budget_per_hour
FROM proj_hours
WHERE total_hours > 0
ORDER BY budget_per_hour DESC
LIMIT 2;

-- 4. Department salary spread (min, max, avg, range, max/min ratio)
SELECT d.department_name,
       COUNT(e.employee_id) AS headcount,
       MIN(e.salary) AS min_salary,
       MAX(e.salary) AS max_salary,
       ROUND(AVG(e.salary), 2) AS avg_salary,
       MAX(e.salary) - MIN(e.salary) AS salary_spread,
       ROUND(1.0 * MAX(e.salary) / MIN(e.salary), 2) AS max_to_min_ratio
FROM departments d
JOIN employees e ON e.department_id = d.department_id
GROUP BY d.department_id, d.department_name
ORDER BY salary_spread DESC, avg_salary DESC;

-- 5. Cross-location staffing: distinct office cities contributing to each project
SELECT p.project_name,
       p.status,
       COUNT(DISTINCT d.location) AS distinct_locations,
       COUNT(DISTINCT ep.employee_id) AS assigned_employees
FROM projects p
LEFT JOIN employee_projects ep ON ep.project_id = p.project_id
LEFT JOIN employees e ON e.employee_id = ep.employee_id
LEFT JOIN departments d ON d.department_id = e.department_id
GROUP BY p.project_id, p.project_name, p.status
ORDER BY distinct_locations DESC, assigned_employees DESC;

-- 6. Under-allocated employees (< 100 total logged hours, including 0-hour bench staff)
SELECT e.employee_id,
       e.first_name || ' ' || e.last_name AS employee_name,
       d.department_name,
       COALESCE(SUM(ep.hours_worked), 0) AS total_logged_hours
FROM employees e
JOIN departments d ON d.department_id = e.department_id
LEFT JOIN employee_projects ep ON ep.employee_id = e.employee_id
GROUP BY e.employee_id, e.first_name, e.last_name, d.department_name
HAVING COALESCE(SUM(ep.hours_worked), 0) < 100
ORDER BY total_logged_hours ASC, e.employee_id;

-- 7. Project workload tier comparison (0 Projects vs 1 Project vs 2+ Projects)
WITH emp_proj_counts AS (
    SELECT e.employee_id,
           e.salary,
           COUNT(ep.project_id) AS project_count
    FROM employees e
    LEFT JOIN employee_projects ep ON ep.employee_id = e.employee_id
    GROUP BY e.employee_id, e.salary
)
SELECT CASE
           WHEN project_count = 0 THEN '0 Projects (Bench)'
           WHEN project_count = 1 THEN '1 Project (Focused)'
           ELSE '2+ Projects (Multi-Project)'
       END AS workload_tier,
       COUNT(*) AS employee_count,
       ROUND(AVG(salary), 2) AS avg_salary
FROM emp_proj_counts
GROUP BY workload_tier
ORDER BY avg_salary DESC;

-- 8. Running project budget across status order
SELECT project_id,
       project_name,
       status,
       budget,
       SUM(budget) OVER (
           ORDER BY CASE status WHEN 'Active' THEN 1 WHEN 'Completed' THEN 2 ELSE 3 END, project_id
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_portfolio_budget
FROM projects
ORDER BY CASE status WHEN 'Active' THEN 1 WHEN 'Completed' THEN 2 ELSE 3 END, project_id;

-- 9. Highest-paid employee outside Engineering
SELECT e.first_name || ' ' || e.last_name AS employee_name,
       d.department_name,
       e.job_title,
       e.salary
FROM employees e
JOIN departments d ON d.department_id = e.department_id
WHERE d.department_name <> 'Engineering'
ORDER BY e.salary DESC
LIMIT 1;

-- 10. Department share of total company payroll (%)
WITH dept_pay AS (
    SELECT d.department_name,
           COUNT(e.employee_id) AS headcount,
           SUM(e.salary) AS dept_payroll
    FROM departments d
    JOIN employees e ON e.department_id = d.department_id
    GROUP BY d.department_id, d.department_name
)
SELECT department_name,
       headcount,
       dept_payroll,
       SUM(dept_payroll) OVER () AS company_payroll,
       ROUND(100.0 * dept_payroll / SUM(dept_payroll) OVER (), 2) AS payroll_share_pct
FROM dept_pay
ORDER BY payroll_share_pct DESC;

-- 11. Employees hired in the same year as their manager (or within 1 year)
SELECT e.first_name || ' ' || e.last_name AS employee_name,
       e.hire_date AS emp_hire_date,
       m.first_name || ' ' || m.last_name AS manager_name,
       m.hire_date AS mgr_hire_date,
       ABS(CAST(strftime('%Y', e.hire_date) AS INTEGER) - CAST(strftime('%Y', m.hire_date) AS INTEGER)) AS hire_year_gap
FROM employees e
JOIN employees m ON e.manager_id = m.employee_id
WHERE ABS(CAST(strftime('%Y', e.hire_date) AS INTEGER) - CAST(strftime('%Y', m.hire_date) AS INTEGER)) <= 1
ORDER BY hire_year_gap, e.hire_date;

-- 12. Each employee's primary vs secondary project by hours worked
WITH emp_work AS (
    SELECT e.first_name || ' ' || e.last_name AS employee_name,
           p.project_name,
           ep.hours_worked,
           ROW_NUMBER() OVER (
               PARTITION BY e.employee_id
               ORDER BY ep.hours_worked DESC, p.project_id ASC
           ) AS workload_rank
    FROM employee_projects ep
    JOIN employees e ON e.employee_id = ep.employee_id
    JOIN projects p ON p.project_id = ep.project_id
)
SELECT employee_name,
       project_name,
       hours_worked,
       CASE WHEN workload_rank = 1 THEN 'Primary Project' ELSE 'Secondary Project' END AS allocation_role
FROM emp_work
ORDER BY employee_name, workload_rank;

-- 13. Salary band distribution with company % share
WITH banded AS (
    SELECT employee_id,
           CASE
               WHEN salary >= 140000 THEN '140k+ (Senior / Lead)'
               WHEN salary >= 100000 THEN '100k-139k (Mid / Core)'
               ELSE 'Under 100k (Junior / Ops)'
           END AS salary_band
    FROM employees
)
SELECT salary_band,
       COUNT(*) AS headcount,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS share_pct
FROM banded
GROUP BY salary_band
ORDER BY headcount DESC;

-- 14. Active vs non-active project hours per employee
SELECT e.first_name || ' ' || e.last_name AS employee_name,
       COALESCE(SUM(CASE WHEN p.status = 'Active' THEN ep.hours_worked ELSE 0 END), 0) AS active_hours,
       COALESCE(SUM(CASE WHEN p.status <> 'Active' THEN ep.hours_worked ELSE 0 END), 0) AS non_active_hours,
       COALESCE(SUM(ep.hours_worked), 0) AS total_hours
FROM employees e
LEFT JOIN employee_projects ep ON ep.employee_id = e.employee_id
LEFT JOIN projects p ON p.project_id = ep.project_id
GROUP BY e.employee_id, e.first_name, e.last_name
ORDER BY active_hours DESC, total_hours DESC;

-- 15. Company-wide engineering & payroll audit summary
SELECT (SELECT COUNT(*) FROM employees) AS total_employees,
       (SELECT SUM(salary) FROM employees) AS total_payroll,
       (SELECT ROUND(AVG(salary), 2) FROM employees) AS avg_salary,
       (SELECT COUNT(*) FROM projects) AS total_projects,
       (SELECT SUM(hours_worked) FROM employee_projects) AS total_logged_hours;
