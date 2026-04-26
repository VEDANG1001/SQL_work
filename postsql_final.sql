SELECT * FROM customers;
SELECT * FROM orders;
SELECT * FROM products;
SELECT * FROM items;



CREATE TABLE  customers(
        cust_id SERIAL PRIMARY KEY,
		cust_name VARCHAR(100) NOT NULL
);
INSERT INTO customers(cust_name)
VALUES
('ved'),
('raju'), 
('man'), 
('meet'),
('soni'),
('awm');


CREATE TABLE orders(
        ord_id SERIAL PRIMARY KEY,
		ord_date DATE NOT NULL,
		cust_id INTEGER NOT NULL,
		FOREIGN KEY (cust_id) REFERENCES
		customers(cust_id)
);
INSERT INTO orders(ord_date,cust_id)
VALUES
('2020-01-05',1),
('2020-01-09',4),
('2020-01-09',1),
('2020-02-01',2),
('2020-03-15',3),
('2020-03-09',2),
('2020-03-21',4),
('2020-04-14',5);


CREATE TABLE  products(
        pro_id SERIAL PRIMARY KEY,
		pro_name VARCHAR(100) NOT NULL,
        price VARCHAR(100) NOT NULL);

ALTER TABLE products
ALTER COLUMN price 
SET DATA TYPE INTEGER USING price::INTEGER;

INSERT INTO products(pro_name, price)
VALUES
('sempoo', 5),
('book',30),
('pen',10),
('box',20),
('file',25),
('colour',80),
('charts',50);

CREATE TABLE  items(
        ite_id SERIAL PRIMARY KEY,
		quantity NUMERIC,
		ord_id INTEGER NOT NULL,
        pro_id INTEGER NOT NULL,
		FOREIGN KEY (ord_id) REFERENCES orders(ord_id),
		FOREIGN KEY (pro_id) REFERENCES products(pro_id) 
		);
INSERT INTO items (ord_id, pro_id, quantity)
VALUES
    (1, 1, 1),  
    (1, 4, 2),  
    (2, 1, 1),  
    (3, 2, 1), 
    (3, 4, 5),
    (4, 3, 1); 
-- // view // --
	
CREATE VIEW SELECT
 p.pro_name,
 o.ord_date,
 c.cust_name,
 p.price,
 i.quantity, 
 (i.quantity*p.price) as toatl
 FROM items i
 JOIN
 products p ON i.pro_id = p.pro_id
 JOIN
 orders o on o.ord_id = i.ord_id
 JOIN
 customers c on o.cust_id = c.cust_id;
--- use of view ---
 select* from billing;

 -- having & roll up(coalese) --

select pro_name, sum(price) from
billing
		group by pro_name
		having sum(price) > 20;

select 
coalesce (pro_name, 'total'),
sum(price) from billing
group by rollup (pro_name)
order by sum(price);


---------------------------------------------------------------------------------------------------

CREATE TABLE employees (
emp_id SERIAL PRIMARY KEY,
fname VARCHAR(50) NOT NULL,
Iname VARCHAR(50) NOT NULL,
email VARCHAR(100) NOT NULL UNIQUE,
dept VARCHAR(50),
salary DECIMAL(10,2) DEFAULT 30000.00,
hire_date DATE NOT NULL DEFAULT CURRENT_DATE
);

INSERT INTO employees (fname, Iname, email, dept, salary, hire_date)
VALUES
('Raj', 'Sharma', 'raj.sharma@example.com', 'IT', 50000.00, '2020-01-15'),
('Priya', 'Singh', 'priya.singh@example.com', 'HR', 45000.00, '2019-03-22'),
('Arjun', 'Verma', 'arjun.verma@example.com', 'IT', 55000.00, '2021-06-01'),
('Suman', 'Patel', 'suman.patel@example.com', 'Finance', 60000.00, '2018-07-30'),
('Kavita', 'Rao', 'kavita.rao@example.com', 'HR', 47000.00, '2020-11-10'),
('Amit', 'Gupta', 'amit.gupta@example.com', 'Marketing', 52000.00, '2020-09-25'),
('Neha', 'Desai', 'neha.desai@example.com', 'IT', 48000.00, '2019-05-18'),
('Rahul', 'Kumar', 'rahul.kumar@example.com', 'IT', 53000.00, '2021-02-14'),
('Anjali', 'Mehta', 'anjali.mehta@example.com', 'Finance', 61000.00, '2018-12-03'),
('Vijay', 'Nair', 'vijay.nair@example.com', 'Marketing', 50000.00, '2020-04-19');

----------------------------------------------------------------------------------------------------------------

--- // PROCEDURE //---
---- stored prodects ----

CREATE OR REPLACE PROCEDURE update_pro(
    pro_new_id INT,
    peo_new_price INT
)
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE products
    SET price =  peo_new_price
    WHERE pro_id = pro_new_id;
END;
$$  ;

call update_pro(3, 25);
select* from products;


--- // PROCEDURE //---
---ex now only call and add value for table crate and add values --
CREATE OR REPLACE PROCEDURE add_employee(
    p_fname VARCHAR,
    p_lname VARCHAR,
    p_email VARCHAR,
    p_dept VARCHAR,
    p_salary NUMERIC
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO employees (fname, lname, email, dept, salary)
    VALUES (p_fname, p_lname, p_email, p_dept, p_salary);
END;
$$;



---- // functions // ----


CREATE OR REPLACE FUNCTION dept_max_sal_emp1(dept_name VARCHAR)
RETURNS TABLE(emp_id INT, fname VARCHAR, salary NUMERIC) 
AS $$
BEGIN
    RETURN QUERY
    SELECT 
        e.emp_id,  e.fname, e.salary
    FROM 
        employees e
    WHERE 
        e.dept = dept_name
        AND e.salary = (
            SELECT MAX(emp.salary)
            FROM employees emp
            WHERE emp.dept = dept_name);
END;
$$ LANGUAGE plpgsql;


select * from dept_max_sal_emp1('HR');
select * from dept_max_sal_emp1('IT');


--- //WINDOWS FUN()//---

SELECT fname, salary,
sum(salary) over(order by salary)
from employees;


SELECT 
row_number() over(order by fname),
fname, salary
from employees;

SELECT 
row_number() over(partition by dept),
fname,dept, salary
from employees;


SELECT 
rank() over(order by salary desc),
fname,dept, salary
from employees;


SELECT 
dense_rank() over(order by salary desc),
fname,dept, salary
from employees;




SELECT 
fname,dept, salary,
lag(salary) over()
from employees;


SELECT 
fname,dept, salary,
lead(salary) over()
from employees;


SELECT 
fname,dept, salary,
 (salary -lead(salary) over(order by salary desc))
 as salary_diff
from employees;



-- //ctm(comman table expression)// --

select dept, avg(salary) as avg_salary 
from employees group by dept ;


with avg_sal as(
 select dept, avg(salary) as avg_salary 
 from employees group by dept 
)
select
e.emp_id, e.fname, e.dept, e.salary, a.avg_salary
from employees e
join avg_sal a on e.dept =a.dept
where e.salary > a.avg_salary;


-----------------------ex - 2 ----------------------------
 select dept, max(salary) as max_salary 
 from employees group by dept ;
 
with max_sal as(
 select dept, max(salary) as max_salary 
 from employees group by dept 
)
select
e.emp_id, e.fname, e.dept, m.max_salary
from employees e
join max_sal m on e.dept =m.dept
where 
 e.salary =m.max_salary;



-- // triggers // --
-- use PROCEDURE for update salary --
---- syntex ------
CREATE TRIGGER  trigger_names
{ BEFORE |AFTER |INSTEAD OF } {INSERT |UPDATE |DELETE |TRUNCATE } 
ON table_names
FOR EACH { ROW | STATEMENT }
EXECUTE FUNCTION trigger_function_name();
-----------------------------------------------------------
-- //use or ex // --
call update_emp_salary(3, -45000); -- call PROCEDURE ---

select* from employees;

CREATE OR REPLACE FUNCTION check_salary()
RETURNS TRIGGER AS $$
BEGIN
IF NEW.salary < 0 THEN NEW.salary = 0;
END IF;
RETURN NEW;
END
$$ LANGUAGE plpgsql;

CREATE TRIGGER before_update_salary
BEFORE INSERT ON employees
FOR EACH ROW
EXECUTE FUNCTION check_salary();
