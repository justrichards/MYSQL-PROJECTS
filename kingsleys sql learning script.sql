SELECT *
FROM parks_and_recreation.employee_demographics;

SELECT first_name, last_name,age, age+10
FROM parks_and_recreation.employee_demographics;

SELECT first_name, last_name,age, (age+10)*20+55^6
FROM parks_and_recreation.employee_demographics;

SELECT DISTINCT gender
FROM parks_and_recreation.employee_demographics;

SELECT *
FROM employee_salary
WHERE first_name="leslie";

SELECT*
FROM employee_salary
WHERE salary >= 50000;


SELECT*
FROM employee_demographics
WHERE gender != "female"
AND age>= 37;
#logical operators

SELECT*
FROM employee_demographics
WHERE age > 40 AND gender = "male";

SELECT*
FROM employee_demographics 
WHERE (first_name = "leslie" OR age= 44) OR age >55;


SELECT*
FROM employee_demographics
WHERE first_name LIKE "a__%";

SELECT*
FROM employee_demographics
WHERE first_name LIKE "%%a__%";


#group by
SELECT*
FROM employee_demographics;


SELECT gender
FROM employee_demographics
GROUP BY gender;

SELECT gender, avg(age)
FROM employee_demographics
GROUP BY gender;

SELECT salary, occupation
FROM employee_salary
GROUP BY salary,occupation;

SELECT gender, avg(age), max(age), min(age)
FROM employee_demographics
GROUP BY gender;




SELECT gender, avg(age), max(age), min(age), count(age)
FROM employee_demographics
GROUP BY gender;


#ORDER BY

SELECT*
FROM employee_demographics
ORDER BY first_name; #BRINGS OUTPUT IN ALPHABETICAL ORDER


SELECT*
FROM employee_demographics
ORDER BY first_name desc; #BRINGS OUTPUT IN DESCENDING ALPHABETICAL ORDER


SELECT*
FROM employee_demographics
ORDER BY gender, age; #BRINGS OUTPUT IN ALPHABETICAL gender and age ORDER

SELECT*
FROM employee_demographics
ORDER BY gender, age desc; #BRINGS OUTPUT IN ALPHABETICAL gender and age descending ORDER


#HAVING VS WHERE 
SELECT gender, avg(age)
from employee_demographics
where avg(age)>40
group by gender; #generates error 


SELECT gender, avg(age)
from employee_demographics
group by gender  
having avg(age)>40;

SELECT occupation, avg(salary)
from employee_salary
where occupation like "%manager%"
group by occupation
having avg(salary)> 75000 ;


#LIMIT AND ALIASING
SELECT*
from employee_demographics
ORDER by gender, age
limit 3; #shows only first 3 outcome

SELECT*
from employee_demographics
ORDER by gender, age
limit 2,1; #takes the 3rd outcome

#aliasing used to change the name of a new column

select gender, avg(age) as avg_age
from employee_demographics
group by gender
having avg_age >40 ;


#JOINS
select*
from employee_demographics;

select*
from employee_salary;

select*
from employee_demographics
inner join employee_salary
	on employee_demographics.employee_id = employee_salary.employee_id
;


select*
from employee_demographics as dem
inner join employee_salary as sal
	on dem.employee_id = sal.employee_id 
;

  select dem.employee_id, age, occupation
from employee_demographics as dem
inner join employee_salary as sal
	on dem.employee_id = sal.employee_id 
;

#outer joins

 select*
from employee_demographics as dem
left join employee_salary as sal
	on dem.employee_id = sal.employee_id #takes info from right table and joins onthe left table
;

select*
from employee_demographics as dem
right join employee_salary as sal
	on dem.employee_id = sal.employee_id;
    
 #self join 
 select*
 from employee_salary emp1
 join employee_salary emp2
 on emp1.employee_id= emp2.employee_id;
 
 select*
 from employee_salary emp1
 join employee_salary emp2
 on emp1.employee_id +1 = emp2.employee_id;
 
 select emp1.employee_id as emp_santa, 
 emp1.first_name as first_name_santa,
 emp1.last_name as last_name_santa,
 emp2.employee_id as emp_name, 
 emp2.first_name as first_name,
 emp2.last_name as last_name
 from employee_salary emp1
 join employee_salary emp2
 on emp1.employee_id +1 = emp2.employee_id;
 
 #joining multiple tables
 
 select*
from employee_demographics as dem
inner join employee_salary as sal
	on dem.employee_id = sal.employee_id 
;

select*
from parks_departments;

select*
from employee_demographics as dem
inner join employee_salary as sal
	on dem.employee_id = sal.employee_id 
    inner join parks_departments as pd
    on sal.dept_id= pd.department_id
;

#unions allow for combination of rows of data from seperate or same table

select*
from employee_demographics
union 
select*
from employee_salary;

select*
from employee_demographics
union all
select*
from employee_salary;

select first_name, last_name
from employee_demographics
union all
select first_name, last_name
from employee_salary;


select first_name, last_name, "old man" AS label
from employee_demographics
WHERE age>40 and gender= "male"
union all
select first_name, last_name, "old lady" as label
from employee_demographics
where age> 40 and gender ="female"
union all
select first_name, last_name,  "highly paid employee" as label
from employee_salary
where salary>70000
order by first_name, last_name
;

#string functions


select first_name, length(first_name) as length_name
from employee_demographics
order by 2;

select first_name, upper(first_name)
from employee_demographics;

select trim("       jesus    ")
;
select ltrim("       jesus    ");
select rtrim("       jesus    ");


select first_name, 
left(first_name, 3),
right(first_name, 4),
substring(first_name,3,2),
birth_date,
substring(birth_date,6,2) birth_month
from employee_demographics;


select first_name, replace(first_name,"a","g")
from employee_salary;

select first_name, locate("an", first_name)
from employee_demographics;

select first_name, last_name,
CONCAT(first_name," ", last_name) AS ful_name
from employee_demographics;


#case statement.......used to add logic to coding
select
first_name, last_name, age,
case
	when age<=30 then "young" 
    when age between 31 and 50 then "adult" else "old"
end as status
from employee_demographics;

select first_name, last_name, salary,
case
	when salary <= 50000 then salary + (salary* 0.05)
    when salary > 50000 then salary + (salary * 0.07)
    when occupation = "finance" then salary + (salary * 0.10)
end as new_salary,
 case
		when dept_id= 6 then salary * .10
    end as bonus
from employee_salary;

;


#subqueries in sql is a query within another query

select*
from employee_demographics
where employee_id in
				( select employee_id
                from employee_salary
                where dept_id=1);
                
 select first_name, salary,
(select avg(salary)
                from employee_salary) as avg_salary
                from employee_salary ;
                
 select avg(max_age)
 from 
 (select gender,
 avg(age) as avg_age,
 max(age)as max_age, min(age)as min_age, 
 count(age)
 from employee_demographics
 group by gender
 )as agg_table;
 
 #windows functions
 
 select gender, avg(salary) as avg_salary
 from employee_demographics as dem
 join employee_salary as sal
 on dem.employee_id = sal.employee_id
 group by gender;

 select gender, avg(salary) over()
 from employee_demographics as dem
 join employee_salary as sal
 on dem.employee_id = sal.employee_id
 ;         
 
 select dem.first_name, dem.last_name, gender, avg(salary) over(partition by gender)
 from employee_demographics as dem
 join employee_salary as sal
 on dem.employee_id = sal.employee_id
 ;     
 
 select dem.first_name, dem.last_name, gender, dem.employee_id, sal.salary,
 sum(salary) over(partition by gender order by dem.employee_id) as rolling_total
 from employee_demographics as dem
 join employee_salary as sal
 on dem.employee_id = sal.employee_id
 ;
 
 
 select dem.first_name, dem.last_name, gender, dem.employee_id, sal.salary,
 sum(salary) over(partition by gender order by dem.employee_id) as rolling_total,
 row_number() over(partition by gender order by salary desc ) as row_rank,
 rank() over(partition by gender order by salary desc ) as rank_number,
 dense_rank() over(partition by gender order by salary desc ) as dense_rank_number
 from employee_demographics as dem
 join employee_salary as sal
 on dem.employee_id = sal.employee_id
 ;
 
 
 
 #ADVANCED SQL
 #COMMON TABLE EXPRESSION (CTEs)
 
 #ALLOWS YOU TO DEFINE A SUBQUERY BLOCK THAT YOU CAN THEN REFERENCE IN THE MAIN QUERY
 
 
 WITH CTE_EXAMPLE as
 (
 SELECT gender, avg(salary) avg_sal, max(salary) as max_sal , min(salary) as min_sal, count(salary) as count_sal
 from employee_demographics as dem 
 join employee_salary as sal
 on dem.employee_id = sal.employee_id
 group by gender
 )
select* 
FROM CTE_EXAMPLE; 
 
 
 WITH CTE_EXAMPLE as
 (
 SELECT gender, avg(salary) avg_sal, max(salary) as max_sal , min(salary) as min_sal, count(salary) as count_sal
 from employee_demographics as dem 
 join employee_salary as sal
 on dem.employee_id = sal.employee_id
 group by gender
 )
select avg(avg_sal)
FROM CTE_EXAMPLE; 

#CTEs DONT STORE, U USE THEM IMMEDIATELY AFTER CREATING THEM NOT LATER

WITH CTE_EXAMPLE as
 (
 SELECT employee_id, gender, birth_date 
 from employee_demographics 
 WHERE birth_date > '1985-01-01'
 ),
 CTE_EXAMPLE2 AS 
 (select employee_id, salary
 from employee_salary
 where salary> 50000
 )
select*
from CTE_EXAMPLE
join CTE_EXAMPLE2
on CTE_EXAMPLE.employee_id = CTE_EXAMPLE2.employee_id ;



#temporary tables
 #temporary tables are tables that are only visible to the session thst they are created in.
 
 create temporary table temp_table
 (first_name varchar(50),
 last_name varchar(50),
 favorite_movie varchar (100) 
 );
 
 insert into temp_table 
 values ("kingsley", "richard", "mission impossible")
 ;
 select*
 from temp_table;
 #creating temp tables from existing data
 
 select*
 from employee_salary;
 
 create temporary table salary_over_50k
 select*
 from employee_salary
 where salary>=50000;
 
 select*
 from salary_over_50k;
 
 
# stored procedures
# a way of keeping your sequel codes to be used over and over again
#saves time when running complex codes 

create procedure salaries ()
select*
from employees_salary
where salary > 50000;

call salaries (),


#working with multiple call procedures

DELIMITER $$
CREATE PROCEDURE large_salary()
BEGIN 
	SELECT*
    FROM employee_salary
    WHERE salary>= 50000;
    SELECT*
    FROM employee_salary
    WHERE salary >=10000;
END $$    
DELIMITER ;
CALL large_salary();

 
 
 
 DELIMITER $$
CREATE PROCEDURE large_salary1(p_employee_id int)
BEGIN 
	SELECT*
    FROM employee_salary
    WHERE employee_id = p_employee_id
    ;
END $$    
DELIMITER ;
call large_salary1(1);


#triggers and events
#auto execute codes. when one table is updated it automatically updates the other one

DELIMITER $$
CREATE TRIGGER employee_insert
	AFTER INSERT ON  employee_salary
    FOR EACH ROW
BEGIN
	INSERT INTO employee_demographics (employee_id, first_name, last_name)
    VALUES (NEW.employee_id, New.first_name, NEW.last_name);
END $$
DELIMITER $$ ;

INSERT INTO employee_salary (employee_id, first_name, last_name, occupation, salary, dept_id)
VALUES (19, "Kingsley", "Rich", "data analyst", 10000, null );

select*
from employee_demographics;

-- events

select*
from employeee_demographics


delimiter $$
create event delete_retirees
on schedule every 30 second
do
begin
select*
from employee_demographics
where age= null;
end $$
delimiter ;

