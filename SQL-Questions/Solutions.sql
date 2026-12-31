use practice;


--Pattern 4 Runnin totals
select * from orders;

select *,
		sum(amount) over (partition by customer_id order by order_date, order_id) as running_total
from orders
order by customer_id, order_date, order_id;
--another way
select *,
		sum(amount) over (partition by customer_id order by order_date rows between unbounded preceding and current row) as running_total
from orders
order by customer_id, order_date, order_id;

--Pattern 5

select * from daily_sales;

select *,
avg(amount*1.0) over (order by sale_date
					rows between 2 preceding and current row) as moving_avg_3d
from daily_sales;

--Pattern 6
with monthly as (select *,
lag(revenue) over(order by month_start) as prev_month_revenue

from monthly_revenue)

select *,
(revenue-prev_month_revenue) as change,
cast((revenue-prev_month_revenue)*100.0/prev_month_revenue as decimal(10,2)) as pct_growth

from monthly;

--Pattern 7
select * from events;

with prev_time as (select *,
	LAG(event_time) over(partition by user_id order by event_time) as prev_time

from events)

,flagged as (select *,
case when prev_time is null or DATEDIFF(minute, prev_time,event_time)>30 then 1 else 0 end as new_session

from prev_time)

,sessionss as (select *, 

sum(new_session) over(partition by user_id order by event_time, event_id) as session_id

from flagged)

select user_id, SESSION_ID,
min(event_time) as session_start,
max(event_time) as session_end,
count(*) as events

from sessionss
group by user_id, session_id
order by USER_ID, SESSION_ID

---
--pattern 8 pivot

select * from sales;

select region,quarter, sum(amount) as total
from sales
group by region,quarter
order by region, quarter;

select region,
sum(case when quarter ='Q1' then amount else 0 end) as q1,
sum(Case when quarter ='Q2' then amount else 0 end) as q2,
sum(Case when quarter ='Q3' then amount else 0 end) as q3,
sum(Case when quarter ='Q4' then amount else 0 end) as q4

from sales
group by region;

--pattern 9


select * from funnel_events;

with user_steps as (select user_id,
max(case when event_name ='view' then 1 else 0 end) as viewed,
max(case when event_name ='cart' then 1 else 0 end) as carted,
max(case when event_name ='purchase' then 1 else 0 end) as purchased

from funnel_events
group by USER_ID
)
select sum(viewed) as viewed,
sum(carted) as carted,
sum(purchased) as purchased,
cast(sum(carted)*100.0/sum(viewed) as decimal(10,2)) as view_to_cart_pct,
cast(sum(purchased)*100.0/sum(carted) as decimal(10,2)) as cart_to_purchase_pct


from user_steps;

--pattern 10

select * from logins;

with first_logins as (select *,
min(login_date) over(partition by user_id) as first_login

from logins
),
activity as (select user_id,login_Date,
first_login,
DATETRUNC(month, first_login) as cohort_month,
DATEDIFF(month,first_login, login_date) as month_number
from first_logins)

select cohort_month, 
count(distinct case when month_number=0 then user_id end) as mo,
count(distinct case when month_number=1 then user_id end) as m1,
count(distinct case when month_number=2 then user_id end) as m2

from activity
group by cohort_month
order by cohort_month

-- pattern 11
--find the employees who earn more than their managers

select * from emp;

select e.emp_name,e.salary, m.emp_name as manager,m.salary

from emp e
left join emp m on (e.manager_id=m.emp_id)
where e.salary>m.salary;

--pattern 12

select * from emp;
--Aman manager_id is null means he is the ceo


--pattern 13

--find customers who have never placed an order
select * from customers;
select * from orders;


select * from customers
where customer_id not in (select distinct customer_id from orders where customer_id is not null);

--use not exists

select * from customers c
where not exists(
	select 1
	from orders o
	where o.customer_id=c.customer_id);

--pattern 14

select * from shop_orders;

select order_date, sum(amount) as total
from shop_orders
group by order_date;
-----------


with dates as (
select cast('2024-01-01' as date) as dt
union all
select dateadd(day,1,dt)
from dates
where dt <'2024-01-08'
),

daily as (
select order_date, sum(amount) as total
from shop_orders
group by order_date
)
select d.dt,coalesce(t.total,0) as total

from dates d
left join daily t on t.order_date=d.dt
order by d.dt;

-- Pattern 15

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

-- Pattern 16
--median and pecentiles
select * from salaries;

select dept, avg(salary) as avg_salary
from salaries
group by dept;

with ranked as (
select *,
ROW_NUMBER() over(partition by dept order by salary) as rn_asc,
ROW_NUMBER() over(partition by dept order by salary desc) as rn_dsc
from salaries
)
select dept, avg(salary*1.0) as median_salary
from ranked
where abs(rn_asc-rn_dsc) <=1
group by dept;

-- Find employees who earn more than their department's average salary.
--Pattern 17

select * from salaries;

with dept_avgs as (select dept,avg(salary*1.0) as avg_salary
from salaries
group  by dept
)
select s.*,a.avg_salary
from salaries s
join dept_avgs a on a.dept=s.dept
where s.salary >a.avg_salary;

--another approach is with a window function

with avg_salary as (select *,
avg(salary*1.0) over (partition by dept) as dept_avg

from salaries
)
select * 
from avg_salary
where salary >dept_avg


--pattern 18

--for each customer find the first product that they bought and the most recent one

select * from purchases;

select distinct customer_id,
FIRST_VALUE(product) over(partition by customer_id order by purchase_date) as first_product,
Last_VALUE(product) over(partition by customer_id order by purchase_date 
								rows between unbounded preceding and unbounded following) as last_product

from purchases;

--pattern 19
--new verses returning customers

select * from purchases;

select *,
min(purchase_date) over (partition by customer_id) as first_purchase
from purchases;

--pattern 20, adding products in the order they are bought

select customer_id, string_agg(product,', ') within group (order by purchase_date) as products
from purchases
group by customer_id;

--patten 21
select customer_id, product, min(purchase_date) as first_bought
from purchases
group by customer_id, product
order by customer_id, first_bought