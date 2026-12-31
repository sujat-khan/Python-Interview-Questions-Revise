-- ============================================================================
-- 20 SQL PATTERNS THAT SOLVE 90% OF INTERVIEW QUESTIONS
-- Practice script  |  NamasteSQL (namastesql.com)  |  Ankit Bansal
-- ============================================================================
-- Written for SQL Server 2022 (SSMS). Patterns 10 and 19 use datetrunc(), which needs SQL Server 2022.
--
-- How to use this file:
--   1. Run the database block below once.
--   2. For each pattern: run its SETUP, read the QUESTION, write your query, compare with the EXPECTED OUTPUT.
--   3. Stuck? Each pattern's solution from the video is inside a /* ... */ block. Select the lines and run them.
--   4. The time next to each pattern is where it starts in the YouTube video.
-- ============================================================================

if db_id('practice') is null create database practice;
go
use practice;
go

-- ============================================================================
-- PATTERN 01: GAPS AND ISLANDS        (video 0:51)
-- ============================================================================

-- SETUP
drop table if exists user_logins;
create table user_logins (user_id int, login_date date);
insert into user_logins values
    (101,'2024-01-01')
  , (101,'2024-01-02')
  , (101,'2024-01-03')
  , (101,'2024-01-03')
  , (101,'2024-01-04')
  , (101,'2024-01-07')
  , (101,'2024-01-08')
  , (102,'2024-01-27')
  , (102,'2024-01-30')
  , (102,'2024-01-31')
  , (102,'2024-02-01')
  , (103,'2024-01-01')
  , (103,'2024-01-03')
  , (103,'2024-01-05');

-- QUESTION
-- Find users who logged in on 3 or more consecutive days.
-- Show streak start, streak end and number of days.

-- Your query:



-- EXPECTED OUTPUT
-- user_id | streak_start | streak_end | streak_days
-- --------+--------------+------------+------------
-- 101     | 2024-01-01   | 2024-01-04 | 4
-- 102     | 2024-01-30   | 2024-02-01 | 3

/* SOLUTION (as written in the video)

select * from user_logins;

with daily as (
    select distinct user_id, login_date
    from user_logins
)
, islands as (
    select user_id, login_date
        , row_number() over (partition by user_id order by login_date) as rn
        , dateadd(day, -row_number() over (partition by user_id order by login_date), login_date) as grp
    from daily
)
select user_id
    , min(login_date) as streak_start
    , max(login_date) as streak_end
    , count(*) as streak_days
from islands
group by user_id, grp
having count(*) >= 3
order by user_id, streak_start;

*/

-- ============================================================================
-- PATTERN 02: DEDUPLICATION        (video 6:05)
-- ============================================================================

-- SETUP
drop table if exists customer_updates;
create table customer_updates (customer_id int, email varchar(40), city varchar(20), updated_at date);
insert into customer_updates values
    (1,'amit@mail.com','Delhi','2024-01-05')
  , (1,'amit@mail.com','Mumbai','2024-03-10')
  , (1,'amit.k@mail.com','Mumbai','2024-06-01')
  , (2,'neha@mail.com','Pune','2024-02-14')
  , (3,'ravi@mail.com','Jaipur','2024-01-20')
  , (3,'ravi@mail.com','Jaipur','2024-01-20')
  , (3,'ravi@mail.com','Chennai','2024-04-02')
  , (4,'sara@mail.com','Kolkata','2024-05-11')
  , (4,'sara.s@mail.com','Kolkata','2024-07-19')
  , (5,'john@mail.com','Bengaluru','2024-03-03')
  , (5,'john@mail.com','Hyderabad','2024-02-01');

-- QUESTION
-- Keep only the latest record for each customer.

-- Your query:



-- EXPECTED OUTPUT
-- customer_id | email           | city      | updated_at
-- ------------+-----------------+-----------+-----------
-- 1           | amit.k@mail.com | Mumbai    | 2024-06-01
-- 2           | neha@mail.com   | Pune      | 2024-02-14
-- 3           | ravi@mail.com   | Chennai   | 2024-04-02
-- 4           | sara.s@mail.com | Kolkata   | 2024-07-19
-- 5           | john@mail.com   | Bengaluru | 2024-03-03

/* SOLUTION (as written in the video)

select * from customer_updates;

select customer_id, max(updated_at) as last_update
from customer_updates
group by customer_id;

with ranked as (
    select *
        , row_number() over (partition by customer_id order by updated_at desc) as rn
    from customer_updates
)
select customer_id, email, city, updated_at
from ranked
where rn = 1;

*/

-- ============================================================================
-- PATTERN 03: TOP N PER GROUP        (video 8:51)
-- ============================================================================

-- SETUP
drop table if exists employees;
create table employees (emp_id int, emp_name varchar(20), dept varchar(20), salary int);
insert into employees values
    (1,'Aman','Sales',70000)
  , (2,'Riya','Sales',65000)
  , (3,'Karan','Sales',65000)
  , (4,'Meera','Sales',50000)
  , (5,'Dev','Engineering',120000)
  , (6,'Isha','Engineering',110000)
  , (7,'Rohan','Engineering',110000)
  , (8,'Tara','Engineering',95000)
  , (9,'Vikram','Engineering',90000)
  , (10,'Pooja','HR',60000)
  , (11,'Sam','HR',55000)
  , (12,'Nina','HR',52000);

-- QUESTION
-- Find the top 2 salaries in each department.
-- If employees earn the same, show all of them.

-- Your query:



-- EXPECTED OUTPUT
-- dept        | emp_name | salary
-- ------------+----------+-------
-- Engineering | Dev      | 120000
-- Engineering | Isha     | 110000
-- Engineering | Rohan    | 110000
-- HR          | Pooja    | 60000
-- HR          | Sam      | 55000
-- Sales       | Aman     | 70000
-- Sales       | Riya     | 65000
-- Sales       | Karan    | 65000

/* SOLUTION (as written in the video)

select * from employees;

with ranked as (
    select *
        , row_number() over (partition by dept order by salary desc) as rn
        , rank() over (partition by dept order by salary desc) as rnk
        , dense_rank() over (partition by dept order by salary desc) as drnk
    from employees
)
select dept, emp_name, salary
from ranked
where drnk <= 2
order by dept, salary desc;

*/

-- ============================================================================
-- PATTERN 04: RUNNING TOTALS        (video 12:00)
-- ============================================================================

-- SETUP
-- Note: Pattern 13 (Anti Join) also uses a table called orders, with different data.
-- If you have run Pattern 13's setup, run this setup again first.
drop table if exists orders;
create table orders (order_id int, customer_id int, order_date date, amount int);
insert into orders values
    (1,1,'2024-01-01',100)
  , (2,1,'2024-01-03',50)
  , (3,1,'2024-01-03',70)
  , (4,1,'2024-01-07',30)
  , (5,2,'2024-01-02',200)
  , (6,2,'2024-01-05',80)
  , (7,2,'2024-01-09',120)
  , (8,3,'2024-01-04',60)
  , (9,3,'2024-01-06',40)
  , (10,3,'2024-01-06',40)
  , (11,3,'2024-01-10',90);

-- QUESTION
-- For every order, show the customer's total spend so far.

-- Your query:



-- EXPECTED OUTPUT
-- order_id | customer_id | order_date | amount | running_total
-- ---------+-------------+------------+--------+--------------
-- 1        | 1           | 2024-01-01 | 100    | 100
-- 2        | 1           | 2024-01-03 | 50     | 150
-- 3        | 1           | 2024-01-03 | 70     | 220
-- 4        | 1           | 2024-01-07 | 30     | 250
-- 5        | 2           | 2024-01-02 | 200    | 200
-- 6        | 2           | 2024-01-05 | 80     | 280
-- 7        | 2           | 2024-01-09 | 120    | 400
-- 8        | 3           | 2024-01-04 | 60     | 60
-- 9        | 3           | 2024-01-06 | 40     | 100
-- 10       | 3           | 2024-01-06 | 40     | 140
-- 11       | 3           | 2024-01-10 | 90     | 230

/* SOLUTION (as written in the video)

select * from orders;

select *
    , sum(amount) over (partition by customer_id
                        order by order_date
                        rows between unbounded preceding and current row) as running_total
from orders
order by customer_id, order_date, order_id;

*/

-- ============================================================================
-- PATTERN 05: MOVING AVERAGES        (video 14:57)
-- ============================================================================

-- SETUP
drop table if exists daily_sales;
create table daily_sales (sale_date date, amount int);
insert into daily_sales values
    ('2024-01-01',100)
  , ('2024-01-02',120)
  , ('2024-01-03',90)
  , ('2024-01-04',150)
  , ('2024-01-05',130)
  , ('2024-01-06',170)
  , ('2024-01-07',110)
  , ('2024-01-08',160)
  , ('2024-01-09',140)
  , ('2024-01-10',200);

-- QUESTION
-- For every day, show the average sales of the last 3 days.

-- Your query:



-- EXPECTED OUTPUT
-- sale_date  | amount | moving_avg_3d
-- -----------+--------+--------------
-- 2024-01-01 | 100    | 100.000000
-- 2024-01-02 | 120    | 110.000000
-- 2024-01-03 | 90     | 103.333333
-- 2024-01-04 | 150    | 120.000000
-- 2024-01-05 | 130    | 123.333333
-- 2024-01-06 | 170    | 150.000000
-- 2024-01-07 | 110    | 136.666666
-- 2024-01-08 | 160    | 146.666666
-- 2024-01-09 | 140    | 136.666666
-- 2024-01-10 | 200    | 166.666666

/* SOLUTION (as written in the video)

select * from daily_sales;

select *
    , avg(amount * 1.0) over (order by sale_date
                        rows between 2 preceding and current row) as moving_avg_3d
from daily_sales;

*/

-- ============================================================================
-- PATTERN 06: MONTH-OVER-MONTH GROWTH        (video 17:15)
-- ============================================================================

-- SETUP
drop table if exists monthly_revenue;
create table monthly_revenue (month_start date, revenue int);
insert into monthly_revenue values
    ('2024-01-01',50000)
  , ('2024-02-01',55000)
  , ('2024-03-01',52000)
  , ('2024-04-01',60000)
  , ('2024-05-01',66000)
  , ('2024-06-01',63000);

-- QUESTION
-- For every month, show last month's revenue, the change and the % growth.

-- Your query:



-- EXPECTED OUTPUT
-- month_start | revenue | prev_revenue | change | pct_growth
-- ------------+---------+--------------+--------+-----------
-- 2024-01-01  | 50000   | NULL         | NULL   | NULL
-- 2024-02-01  | 55000   | 50000        | 5000   | 10.00
-- 2024-03-01  | 52000   | 55000        | -3000  | -5.45
-- 2024-04-01  | 60000   | 52000        | 8000   | 15.38
-- 2024-05-01  | 66000   | 60000        | 6000   | 10.00
-- 2024-06-01  | 63000   | 66000        | -3000  | -4.55

/* SOLUTION (as written in the video)

select * from monthly_revenue;

with monthly as (
    select *
        , lag(revenue) over (order by month_start) as prev_revenue
    from monthly_revenue
)
select *
    , revenue - prev_revenue as change
    , cast((revenue - prev_revenue) * 100.0 / prev_revenue as decimal(10,2)) as pct_growth
from monthly;

*/

-- ============================================================================
-- PATTERN 07: SESSIONIZATION        (video 19:44)
-- ============================================================================

-- SETUP
drop table if exists events;
create table events (event_id int, user_id int, event_time datetime2(0));
insert into events values
    (1,1,'2024-03-01 09:00')
  , (2,1,'2024-03-01 09:10')
  , (3,1,'2024-03-01 09:25')
  , (4,1,'2024-03-01 10:30')
  , (5,1,'2024-03-01 10:45')
  , (6,1,'2024-03-01 13:00')
  , (7,2,'2024-03-01 11:00')
  , (8,2,'2024-03-01 11:40')
  , (9,2,'2024-03-01 11:55')
  , (10,2,'2024-03-01 12:05');

-- QUESTION
-- A new session starts after more than 30 minutes of inactivity.
-- Show each session's start, end and number of events.

-- Your query:



-- EXPECTED OUTPUT
-- user_id | session_id | session_start       | session_end         | events
-- --------+------------+---------------------+---------------------+-------
-- 1       | 1          | 2024-03-01 09:00:00 | 2024-03-01 09:25:00 | 3
-- 1       | 2          | 2024-03-01 10:30:00 | 2024-03-01 10:45:00 | 2
-- 1       | 3          | 2024-03-01 13:00:00 | 2024-03-01 13:00:00 | 1
-- 2       | 1          | 2024-03-01 11:00:00 | 2024-03-01 11:00:00 | 1
-- 2       | 2          | 2024-03-01 11:40:00 | 2024-03-01 12:05:00 | 3

/* SOLUTION (as written in the video)

select * from events;

with with_prev as (
    select *
        , lag(event_time) over (partition by user_id order by event_time) as prev_time
    from events
)
, flagged as (
    select *
        , case when prev_time is null
                 or datediff(minute, prev_time, event_time) > 30
               then 1 else 0 end as new_session
    from with_prev
)
, sessions as (
    select *
        , sum(new_session) over (partition by user_id order by event_time, event_id) as session_id
    from flagged
)
select user_id, session_id
    , min(event_time) as session_start
    , max(event_time) as session_end
    , count(*) as events
from sessions
group by user_id, session_id
order by user_id, session_id;

*/

-- ============================================================================
-- PATTERN 08: PIVOT WITH CONDITIONAL AGGREGATION        (video 23:18)
-- ============================================================================

-- SETUP
drop table if exists sales;
create table sales (sale_id int, region varchar(10), quarter char(2), amount int);
insert into sales values
    (1,'North','Q1',100)
  , (2,'North','Q1',50)
  , (3,'North','Q2',200)
  , (4,'North','Q3',120)
  , (5,'South','Q1',80)
  , (6,'South','Q2',90)
  , (7,'South','Q4',150)
  , (8,'East','Q2',70)
  , (9,'East','Q3',60)
  , (10,'East','Q3',40);

-- QUESTION
-- Show total sales per region, with one column for each quarter.

-- Your query:



-- EXPECTED OUTPUT
-- region | q1  | q2  | q3  | q4
-- -------+-----+-----+-----+----
-- East   | 0   | 70  | 100 | 0
-- North  | 150 | 200 | 120 | 0
-- South  | 80  | 90  | 0   | 150

/* SOLUTION (as written in the video)

select * from sales;

select region, quarter, sum(amount) as total
from sales
group by region, quarter
order by region, quarter;

select region
    , sum(case when quarter = 'Q1' then amount else 0 end) as q1
    , sum(case when quarter = 'Q2' then amount else 0 end) as q2
    , sum(case when quarter = 'Q3' then amount else 0 end) as q3
    , sum(case when quarter = 'Q4' then amount else 0 end) as q4
from sales
group by region;

*/

-- ============================================================================
-- PATTERN 09: FUNNEL ANALYSIS        (video 26:18)
-- ============================================================================

-- SETUP
drop table if exists funnel_events;
create table funnel_events (user_id int, event_name varchar(10), event_date date);
insert into funnel_events values
    (1,'view','2024-05-01')
  , (1,'cart','2024-05-01')
  , (1,'purchase','2024-05-02')
  , (2,'view','2024-05-01')
  , (2,'cart','2024-05-03')
  , (3,'view','2024-05-02')
  , (3,'view','2024-05-04')
  , (4,'view','2024-05-02')
  , (4,'cart','2024-05-02')
  , (4,'purchase','2024-05-02')
  , (5,'view','2024-05-03')
  , (6,'view','2024-05-03')
  , (6,'cart','2024-05-04')
  , (7,'view','2024-05-05');

-- QUESTION
-- How many users viewed, added to cart and purchased?
-- What % moved from each step to the next?

-- Your query:



-- EXPECTED OUTPUT
-- viewed | carted | purchased | view_to_cart_pct | cart_to_purchase_pct
-- -------+--------+-----------+------------------+---------------------
-- 7      | 4      | 2         | 57.14            | 50.00

/* SOLUTION (as written in the video)

select * from funnel_events;

select event_name, count(*) as events
from funnel_events
group by event_name;

with user_steps as (
    select user_id
        , max(case when event_name = 'view' then 1 else 0 end) as viewed
        , max(case when event_name = 'cart' then 1 else 0 end) as carted
        , max(case when event_name = 'purchase' then 1 else 0 end) as purchased
    from funnel_events
    group by user_id
)
select sum(viewed) as viewed
    , sum(carted) as carted
    , sum(purchased) as purchased
    , cast(sum(carted) * 100.0 / sum(viewed) as decimal(5,2)) as view_to_cart_pct
    , cast(sum(purchased) * 100.0 / sum(carted) as decimal(5,2)) as cart_to_purchase_pct
from user_steps;

*/

-- ============================================================================
-- PATTERN 10: RETENTION COHORTS        (video 29:25)
-- ============================================================================

-- SETUP
drop table if exists logins;
create table logins (user_id int, login_date date);
insert into logins values
    (1,'2024-01-05')
  , (1,'2024-02-10')
  , (1,'2024-03-12')
  , (2,'2024-01-28')
  , (2,'2024-02-03')
  , (3,'2024-01-15')
  , (3,'2024-03-02')
  , (4,'2024-02-02')
  , (4,'2024-03-05')
  , (5,'2024-02-14')
  , (5,'2024-02-20')
  , (5,'2024-03-18')
  , (6,'2024-02-25')
  , (7,'2024-03-03');

-- QUESTION
-- Group users by the month of their first login (cohort),
-- and count how many were active 1 and 2 months later.

-- Your query:



-- EXPECTED OUTPUT
-- cohort_month | m0 | m1 | m2
-- -------------+----+----+---
-- 2024-01-01   | 3  | 2  | 2
-- 2024-02-01   | 3  | 2  | 0
-- 2024-03-01   | 1  | 0  | 0

/* SOLUTION (as written in the video)

select * from logins;

with first_logins as (
    select *
        , min(login_date) over (partition by user_id) as first_login
    from logins
)
, activity as (
    select user_id, login_date
        , datetrunc(month, first_login) as cohort_month
        , datediff(month, first_login, login_date) as month_number
    from first_logins
)
select cohort_month
    , count(distinct case when month_number = 0 then user_id end) as m0
    , count(distinct case when month_number = 1 then user_id end) as m1
    , count(distinct case when month_number = 2 then user_id end) as m2
from activity
group by cohort_month
order by cohort_month;

*/

-- ============================================================================
-- PATTERN 11: SELF JOIN        (video 32:54)
-- ============================================================================

-- SETUP
drop table if exists emp;
create table emp (emp_id int, emp_name varchar(20), manager_id int, salary int);
insert into emp values
    (1,'Aman',NULL,200000)
  , (2,'Riya',1,120000)
  , (3,'Karan',1,150000)
  , (4,'Meera',2,125000)
  , (5,'Dev',2,90000)
  , (6,'Isha',3,140000)
  , (7,'Rohan',3,160000)
  , (8,'Tara',6,145000);

-- QUESTION
-- Find employees who earn more than their manager.

-- Your query:



-- EXPECTED OUTPUT
-- emp_name | salary | manager_name | manager_salary
-- ---------+--------+--------------+---------------
-- Meera    | 125000 | Riya         | 120000
-- Rohan    | 160000 | Karan        | 150000
-- Tara     | 145000 | Isha         | 140000

/* SOLUTION (as written in the video)

select * from emp;

select * from emp e;
select * from emp m;

select e.emp_name, e.salary, m.emp_name as manager_name, m.salary as manager_salary
from emp e
left join emp m on e.manager_id = m.emp_id
where e.salary > m.salary;

*/

-- ============================================================================
-- PATTERN 12: HIERARCHY WITH RECURSIVE CTE        (video 36:14)
-- ============================================================================

-- SETUP
-- Note: Same emp table as Pattern 11.
drop table if exists emp;
create table emp (emp_id int, emp_name varchar(20), manager_id int, salary int);
insert into emp values
    (1,'Aman',NULL,200000)
  , (2,'Riya',1,120000)
  , (3,'Karan',1,150000)
  , (4,'Meera',2,125000)
  , (5,'Dev',2,90000)
  , (6,'Isha',3,140000)
  , (7,'Rohan',3,160000)
  , (8,'Tara',6,145000);

-- QUESTION
-- For every employee, show their level and the reporting chain from the CEO.

-- Your query:



-- EXPECTED OUTPUT
-- emp_id | emp_name | manager_id | level | path
-- -------+----------+------------+-------+---------------------------
-- 1      | Aman     | NULL       | 1     | Aman
-- 3      | Karan    | 1          | 2     | Aman > Karan
-- 6      | Isha     | 3          | 3     | Aman > Karan > Isha
-- 8      | Tara     | 6          | 4     | Aman > Karan > Isha > Tara
-- 7      | Rohan    | 3          | 3     | Aman > Karan > Rohan
-- 2      | Riya     | 1          | 2     | Aman > Riya
-- 5      | Dev      | 2          | 3     | Aman > Riya > Dev
-- 4      | Meera    | 2          | 3     | Aman > Riya > Meera

/* SOLUTION (as written in the video)

select * from emp;

with org as (
    select emp_id, emp_name, manager_id, 1 as level
        , cast(emp_name as varchar(200)) as path
    from emp
    where manager_id is null
    union all
    select e.emp_id, e.emp_name, e.manager_id, o.level + 1
        , cast(o.path + ' > ' + e.emp_name as varchar(200))
    from emp e
    join org o on e.manager_id = o.emp_id
)
select * from org
order by path;

*/

-- ============================================================================
-- PATTERN 13: ANTI JOIN        (video 39:08)
-- ============================================================================

-- SETUP
-- Note: This replaces the orders table from Pattern 04 (Running Totals).
drop table if exists customers;
drop table if exists orders;
create table customers (customer_id int, customer_name varchar(20));
insert into customers values
    (1,'Amit')
  , (2,'Neha')
  , (3,'Ravi')
  , (4,'Sara')
  , (5,'John');
create table orders (order_id int, customer_id int, order_date date, amount int);
insert into orders values
    (1,1,'2024-01-01',100)
  , (2,1,'2024-01-03',50)
  , (3,2,'2024-01-02',200)
  , (4,3,'2024-01-04',60)
  , (5,NULL,'2024-01-05',80)
  , (6,2,'2024-01-06',40);

-- QUESTION
-- Find customers who have never placed an order.

-- Your query:



-- EXPECTED OUTPUT
-- customer_id | customer_name | order_id
-- ------------+---------------+---------
-- 4           | Sara          | NULL
-- 5           | John          | NULL

/* SOLUTION (as written in the video)

select * from customers;
select * from orders;

select *
from customers c
where not exists (
    select 1
    from orders o
    where o.customer_id = c.customer_id
);

select c.*, o.order_id
from customers c
left join orders o on o.customer_id = c.customer_id
where o.order_id is null;

*/

-- ============================================================================
-- PATTERN 14: MISSING DATES (DATE SPINE)        (video 41:47)
-- ============================================================================

-- SETUP
drop table if exists shop_orders;
create table shop_orders (order_id int, order_date date, amount int);
insert into shop_orders values
    (1,'2024-01-01',100)
  , (2,'2024-01-01',50)
  , (3,'2024-01-02',80)
  , (4,'2024-01-04',120)
  , (5,'2024-01-05',60)
  , (6,'2024-01-08',90);

-- QUESTION
-- Show total sales for every day from Jan 1 to Jan 8,
-- including days with no sales (as 0).

-- Your query:



-- EXPECTED OUTPUT
-- dt         | total
-- -----------+------
-- 2024-01-01 | 150
-- 2024-01-02 | 80
-- 2024-01-03 | 0
-- 2024-01-04 | 120
-- 2024-01-05 | 60
-- 2024-01-06 | 0
-- 2024-01-07 | 0
-- 2024-01-08 | 90

/* SOLUTION (as written in the video)

select * from shop_orders;

select order_date, sum(amount) as total
from shop_orders
group by order_date;

with dates as (
    select cast('2024-01-01' as date) as dt
    union all
    select dateadd(day, 1, dt)
    from dates
    where dt < '2024-01-08'
)
, daily as (
    select order_date, sum(amount) as total
    from shop_orders
    group by order_date
)
select d.dt, coalesce(t.total, 0) as total
from dates d
left join daily t on t.order_date = d.dt
order by d.dt;

*/

-- ============================================================================
-- PATTERN 15: OVERLAPPING RANGES        (video 44:31)
-- ============================================================================

-- SETUP
drop table if exists bookings;
create table bookings (booking_id int, room char(1), start_date date, end_date date);
insert into bookings values
    (1,'A','2024-01-01','2024-01-04')
  , (2,'A','2024-01-03','2024-01-06')
  , (3,'A','2024-01-06','2024-01-08')
  , (4,'B','2024-01-02','2024-01-05')
  , (5,'B','2024-01-05','2024-01-09')
  , (6,'B','2024-01-07','2024-01-10');

-- QUESTION
-- Find pairs of bookings for the same room that overlap.
-- end_date is the checkout day (a new guest can arrive that day).

-- Your query:



-- EXPECTED OUTPUT
-- room | booking_a | start_a    | end_a      | booking_b | start_b    | end_b
-- -----+-----------+------------+------------+-----------+------------+-----------
-- A    | 1         | 2024-01-01 | 2024-01-04 | 2         | 2024-01-03 | 2024-01-06
-- B    | 5         | 2024-01-05 | 2024-01-09 | 6         | 2024-01-07 | 2024-01-10

/* SOLUTION (as written in the video)

select * from bookings;

select a.room
    , a.booking_id as booking_a, a.start_date as start_a, a.end_date as end_a
    , b.booking_id as booking_b, b.start_date as start_b, b.end_date as end_b
from bookings a
join bookings b
    on a.room = b.room
    and a.booking_id < b.booking_id
    and a.start_date < b.end_date
    and b.start_date < a.end_date;

*/

-- ============================================================================
-- PATTERN 16: MEDIAN & PERCENTILES        (video 46:56)
-- ============================================================================

-- SETUP
drop table if exists salaries;
create table salaries (emp_id int, dept varchar(20), emp_name varchar(20), salary int);
insert into salaries values
    (1,'Engineering','Dev',80000)
  , (2,'Engineering','Isha',95000)
  , (3,'Engineering','Rohan',100000)
  , (4,'Engineering','Tara',120000)
  , (5,'Engineering','Vikram',200000)
  , (6,'HR','Pooja',45000)
  , (7,'HR','Sam',55000)
  , (8,'HR','Nina',60000)
  , (9,'Sales','Meera',40000)
  , (10,'Sales','Riya',50000)
  , (11,'Sales','Karan',70000)
  , (12,'Sales','Aman',90000);

-- QUESTION
-- Find the median salary of each department.

-- Your query:



-- EXPECTED OUTPUT
-- dept        | median_salary
-- ------------+--------------
-- Engineering | 100000.0
-- HR          | 55000.0
-- Sales       | 60000.0

/* SOLUTION (as written in the video)

select * from salaries;

select dept, avg(salary) as avg_salary
from salaries
group by dept;

with ranked as (
    select *
        , row_number() over (partition by dept order by salary) as rn_asc
        , row_number() over (partition by dept order by salary desc) as rn_desc
    from salaries
)
select dept, avg(salary * 1.0) as median_salary
from ranked
where abs(rn_asc - rn_desc) <= 1
group by dept;

select distinct dept
    , percentile_cont(0.5) within group (order by salary)
        over (partition by dept) as median_salary
from salaries;

*/

-- ============================================================================
-- PATTERN 17: COMPARE TO GROUP AVERAGE        (video 50:14)
-- ============================================================================

-- SETUP
-- Note: Same salaries table as Pattern 16.
drop table if exists salaries;
create table salaries (emp_id int, dept varchar(20), emp_name varchar(20), salary int);
insert into salaries values
    (1,'Engineering','Dev',80000)
  , (2,'Engineering','Isha',95000)
  , (3,'Engineering','Rohan',100000)
  , (4,'Engineering','Tara',120000)
  , (5,'Engineering','Vikram',200000)
  , (6,'HR','Pooja',45000)
  , (7,'HR','Sam',55000)
  , (8,'HR','Nina',60000)
  , (9,'Sales','Meera',40000)
  , (10,'Sales','Riya',50000)
  , (11,'Sales','Karan',70000)
  , (12,'Sales','Aman',90000);

-- QUESTION
-- Find employees who earn more than their department's average salary.

-- Your query:



-- EXPECTED OUTPUT
-- emp_id | dept        | emp_name | salary | dept_avg
-- -------+-------------+----------+--------+--------------
-- 4      | Engineering | Tara     | 120000 | 119000.000000
-- 5      | Engineering | Vikram   | 200000 | 119000.000000
-- 7      | HR          | Sam      | 55000  | 53333.333333
-- 8      | HR          | Nina     | 60000  | 53333.333333
-- 11     | Sales       | Karan    | 70000  | 62500.000000
-- 12     | Sales       | Aman     | 90000  | 62500.000000

/* SOLUTION (as written in the video)

select * from salaries;

with dept_avgs as (
    select dept, avg(salary * 1.0) as dept_avg
    from salaries
    group by dept
)
select s.*, a.dept_avg
from salaries s
join dept_avgs a on a.dept = s.dept
where s.salary > a.dept_avg;

with with_avg as (
    select *
        , avg(salary * 1.0) over (partition by dept) as dept_avg
    from salaries
)
select *
from with_avg
where salary > dept_avg;

*/

-- ============================================================================
-- PATTERN 18: FIRST & LAST VALUE        (video 53:30)
-- ============================================================================

-- SETUP
drop table if exists purchases;
create table purchases (purchase_id int, customer_id int, purchase_date date, product varchar(20));
insert into purchases values
    (1,1,'2024-01-05','Laptop')
  , (2,1,'2024-02-10','Mouse')
  , (3,1,'2024-03-15','Monitor')
  , (4,2,'2024-01-20','Phone')
  , (5,2,'2024-03-02','Case')
  , (6,3,'2024-02-01','Tablet')
  , (7,3,'2024-02-18','Pen')
  , (8,3,'2024-04-01','Keyboard')
  , (9,3,'2024-04-20','Pen');

-- QUESTION
-- For each customer, show their first and their most recent product.

-- Your query:



-- EXPECTED OUTPUT
-- customer_id | first_product | last_product
-- ------------+---------------+-------------
-- 1           | Laptop        | Monitor
-- 2           | Phone         | Case
-- 3           | Tablet        | Pen

/* SOLUTION (as written in the video)

select * from purchases;

select distinct customer_id
    , first_value(product) over (partition by customer_id order by purchase_date) as first_product
    , last_value(product) over (partition by customer_id order by purchase_date
                                rows between unbounded preceding and unbounded following) as last_product
from purchases;

*/

-- ============================================================================
-- PATTERN 19: NEW VS RETURNING CUSTOMERS        (video 56:16)
-- ============================================================================

-- SETUP
-- Note: Same purchases table as Pattern 18.
drop table if exists purchases;
create table purchases (purchase_id int, customer_id int, purchase_date date, product varchar(20));
insert into purchases values
    (1,1,'2024-01-05','Laptop')
  , (2,1,'2024-02-10','Mouse')
  , (3,1,'2024-03-15','Monitor')
  , (4,2,'2024-01-20','Phone')
  , (5,2,'2024-03-02','Case')
  , (6,3,'2024-02-01','Tablet')
  , (7,3,'2024-02-18','Pen')
  , (8,3,'2024-04-01','Keyboard')
  , (9,3,'2024-04-20','Pen');

-- QUESTION
-- For each month, count new customers (first month of buying)
-- and returning customers.

-- Your query:



-- EXPECTED OUTPUT
-- purchase_month | new_customers | returning_customers
-- ---------------+---------------+--------------------
-- 2024-01-01     | 2             | 0
-- 2024-02-01     | 1             | 1
-- 2024-03-01     | 0             | 2
-- 2024-04-01     | 0             | 1

/* SOLUTION (as written in the video)

select * from purchases;

with firsts as (
    select *
        , min(purchase_date) over (partition by customer_id) as first_purchase
    from purchases
)
, typed as (
    select customer_id
        , datetrunc(month, purchase_date) as purchase_month
        , case when datetrunc(month, purchase_date) = datetrunc(month, first_purchase)
               then 'new' else 'returning' end as customer_type
    from firsts
)
select purchase_month
    , count(distinct case when customer_type = 'new' then customer_id end) as new_customers
    , count(distinct case when customer_type = 'returning' then customer_id end) as returning_customers
from typed
group by purchase_month
order by purchase_month;

*/

-- ============================================================================
-- PATTERN 20: STRING AGGREGATION        (video 58:57)
-- ============================================================================

-- SETUP
-- Note: Same purchases table as Pattern 18.
drop table if exists purchases;
create table purchases (purchase_id int, customer_id int, purchase_date date, product varchar(20));
insert into purchases values
    (1,1,'2024-01-05','Laptop')
  , (2,1,'2024-02-10','Mouse')
  , (3,1,'2024-03-15','Monitor')
  , (4,2,'2024-01-20','Phone')
  , (5,2,'2024-03-02','Case')
  , (6,3,'2024-02-01','Tablet')
  , (7,3,'2024-02-18','Pen')
  , (8,3,'2024-04-01','Keyboard')
  , (9,3,'2024-04-20','Pen');

-- QUESTION
-- For each customer, list their products in one line, in purchase order.

-- Your query:



-- EXPECTED OUTPUT
-- customer_id | products
-- ------------+-----------------------
-- 1           | Laptop, Mouse, Monitor
-- 2           | Phone, Case
-- 3           | Tablet, Pen, Keyboard

/* SOLUTION (as written in the video)

select * from purchases;

select customer_id, string_agg(product, ', ') within group (order by purchase_date) as products
from purchases
group by customer_id;

with products as (
    select customer_id, product, min(purchase_date) as first_bought
    from purchases
    group by customer_id, product
)
select customer_id
    , string_agg(product, ', ') within group (order by first_bought) as products
from products
group by customer_id;

*/

-- ============================================================================
-- Cheat sheet with all 20 patterns + 100+ more SQL interview problems: namastesql.com
-- ============================================================================
