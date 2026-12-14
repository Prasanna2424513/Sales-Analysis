use classicmodels;
#Q1(a)
select employeeNumber, firstName,lastName from employees
 where jobTitle = "Sales Rep" and reportsTo = 1102;
 #Q1(b)
 select  distinct productline from products 
 where productLine like "%cars" ;
 #Q2
 select customerNumber,customerName,
 case
 when country in("usa","Canada") then "north america"
 when country in("uk","france","germany") then "europe"
 else "other"
 end as CustomerSegment
 from customers;
 #Q3(a)
 select productCode, sum(quantityOrdered) as total_quantity
 from orderdetails group by productCode
 order by total_quantity desc
 limit 10;
 #Q3(b)
 select monthname(paymentdate) as payment_month,
 count(*) as payment_count
 from payments
 group by month(paymentdate),monthname(paymentdate)
 having count(*) >20 
 order by payment_count desc;
 #Q4(a)
 create database Customers_Orders;
 use customers_orders;
 create table Customers (
 customer_id int primary key auto_increment,
 first_name varchar(50) not null,
 last_name varchar(50) not null,
 email varchar(255) unique,
 phone_number varchar(20) );
 describe customer;
 #Q4(b)
 create table Orders(
 order_id int primary key auto_increment,
 customer_id int,
 order_date date,
 total_amount decimal(10,2),
 foreign key(customer_id) references customers(customer_id),
 check (total_amount > 0) 
 );
 describe orders;
 use classicmodels;
 #Q5
 select
 c.country,count(o.ordernumber) as order_count
 from customers c 
 join orders o
 on c.customernumber = o.customernumber
 group by c.country
 order by order_count desc
 limit 5;
 #Q6
 
 use Customers_Orders ;
 create table project(
 employeeid int primary key auto_increment,
 fullname varchar(50) not null,
 gender varchar(10),
 managerid int,
 check(gender in("male","female")));
 describe project;
 insert into project (employeeid,fullname,gender,managerid)
 values 
 (1,"Pranaya","male",3),
 (2,"Priyanka","female",1),
 (3,"Preety","female",null),
 (4,"Anurag","male",1),
 (5,"Sambit","male",1),
 (6,"Rajesh","male",3),
 (7,"Hina","female",3);
 select * from project;
 select 
 m.fullname as "manager name",
 e.fullname as "emp name" from project e
 join project m 
 on e.managerid = m.employeeid
 order by m.employeeid,e.employeeid;
 #Q7
 create table facility(
 facility_id int,
 name varchar(50),
 state varchar(50),
 country varchar(50)
 );
 alter table facility
 modify facility_id int primary key auto_increment;
 alter table facility 
  add city varchar(50) not null after name;
  describe facility;
  use classicmodels;
  #Q8
  create or replace view product_category_sales as
  select 
	p.productline,
    sum(od.quantityordered * od.priceEach) as total_sales,
    count(distinct od.ordernumber) as number_of_orders
    from products p
    join orderdetails od
    on p.productcode = od.productcode
    join orders o
    on od.ordernumber = o.ordernumber
    join productlines p1
    on p.productline = p1.productline
    group by p.productline;
select * from product_category_sales;
#Q9
delimiter //
create procedure get_country_payments(
in p_year int,
in p_country varchar(50)
)
begin
select year(p.paymentdate) as payment_year,
c.country,
concat(round(sum(p.amount)/1000),"k") 
as total_payment  from payments p
join customers c 
on p.customernumber = c.customernumber
where year(p.paymentdate) = p_year
and c.country = p_country
group by year(p.paymentdate),c.country;
end // 

delimiter ;
call get_country_payments(2003,"france");
#Q10(a)
select 
c.customername,
count(o.ordernumber) as order_frequency,
rank() over(
order by count(o.ordernumber) desc) as customer_rank
from customers c
left join orders o
on c.customernumber = o.customernumber
group by
c.customernumber,
c.customername
order by customer_rank;
#Q10(b)
use classicmodels;
with monthly_orders as(
select year(orderdate) as order_year,
month(orderdate) as month_number,
monthname(orderdate) as month_name,
count(*) as order_count
from orders
group by year(orderdate),
month(orderdate),
monthname(orderdate) 
)
select order_year,
month_name,
order_count,
concat(
round((order_count-LAG(order_count)over(
partition by month_number
order by order_year) )/
 LAG(order_count) over(partition by month_number 
order by order_year )* 100),"%") as yoy_percentage 
from monthly_orders
order by order_year,month_number;
#Q11
select productline, count(*) as count
from products
where buyprice > (select avg(buyprice) from products) 
group by productline;
#Q12
use customers_orders;
create table emp_eh(empid int primary key,empname varchar(100),emailaddress varchar (100));
delimiter //
create procedure insert_emp_eh(
	in p_empid int,
    in p_empname varchar(100),
    in p_emailaddress varchar(100)
    )
    begin
    declare exit handler for sqlexception
    begin
    select "error occured" as messsage;
    end;
    insert into emp_eh(empid,empname,emailaddress)
    values(p_empid,p_empname,p_emailaddress);
    end //
    delimiter ;
call insert_emp_eh(1,"john","john@gmail.com");
call insert_emp_eh(1,"david","david@gmail.com");
select * from emp_eh;
#Q13
Create table emp_bit(
	name varchar(100),
    Occupation varchar(100),
    working_date date,
    working_hours int);
insert into emp_bit values
("Robin","Scientist","2020-10-04",12),
("Warner","Engineer","2020-10-04",10),
("Peter","Actor","2020-10-04",13),
("Macro","Doctor","2020-10-04",14),
("Brayden","Teacher","2020-10-04",12),
("Antonio","Business","2020-10-04",11);
delimiter //
create trigger before_insert_emp_bit
before insert on emp_bit
for each row
begin
	if new.working_hours < 0 then
		set new.working_hours = ABS(new.working_hours);
	end if;
end //
delimiter ;
insert into emp_bit values ("john","engineer","2020-10-05", -8);
select * from emp_bit;








    
  
  
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
