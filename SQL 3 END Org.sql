create database if not exists students_db;
use students_db;
create table if not exists learners(
learner_id int primary key,
full_name varchar(100),
country varchar(100)
);
create table if not exists courses(
course_id int primary key,
course_name varchar(100),
category varchar(100),
unit_price decimal(10,2)
);
create table if not exists purchases(
purchase_id int primary key,
learner_id int,
course_id int,
foreign key (learner_id) references learners(learner_id),
foreign key (course_id) references courses(course_id),
quantity int,
purchase_date date
);
insert into learners(learner_id,full_name,country) values
(111,'tamil arasan', 'india'),
(112,'john paul', 'usa'),
(113,'priya dharshini', 'london'),
(114,'radha krishnan', 'india'),
(115,'sakthi vel', 'singapore');
insert into courses(course_id,course_name,category,unit_price) values
(211,'hr management','hr',55999.00),
(212,'sql','it',44999.00),
(213,'digital marketing','marketing',33999.00),
(214,'tally','finance',22999.00),
(215,'python','it',11999.00),
(216,'spoken english','language',1999.00);
insert into purchases(purchase_id,learner_id,course_id,quantity,purchase_date) values
(301,111,211,1,'2026-01-10'),
(302,112,212,2,'2026-01-12'),
(303,113,213,3,'2026-01-14'),
(304,114,214,4,'2026-02-01'),
(305,115,215,5,'2026-02-03'),
(306,111,216,6,'2026-02-05');
select l.full_name as 'Learner_Name',
c.course_name as 'Course_Name',
c.category as 'Category',
p.quantity as 'Quantity',
round(p.quantity*c.unit_price,2) as 'Total_Amount',
purchase_date as 'Purchase_Date' from purchases p 
inner join learners l on p.learner_id=l.learner_id
inner join courses c on p.course_id=c.course_id
order by 'Total_Amount' desc;
select l.full_name as 'Learner_Name',
c.course_name as 'Course_Name',
c.category as 'Category',
p.quantity as 'Quantity',
round(p.quantity*c.unit_price,2) as 'Total_Amount',
purchase_date as 'Purchase_Date' from purchases p 
left join learners l on p.learner_id=l.learner_id
left join courses c on p.course_id=c.course_id
order by 'Total_Amount' desc;
select l.full_name as 'Learner_Name',
c.course_name as 'Course_Name',
c.category as 'Category',
p.quantity as 'Quantity',
round(p.quantity*c.unit_price,2) as 'Total_Amount',
purchase_date as 'Purchase_Date' from purchases p 
right join learners l on p.learner_id=l.learner_id
left join courses c on p.course_id=c.course_id
order by 'Total_Amount' desc;
select
LE.full_name as 'Learner_Name',
LE.country as 'Country',
round(sum(PU.quantity*CO.unit_price),2) as Total_Spending from learners LE 
inner join purchases PU on LE.learner_id=PU.learner_id
inner join courses CO on PU.course_id=CO.course_id
group by LE.learner_id, LE.full_name,LE.country
order by Total_Spending desc;
SELECT
  CO.course_name AS Course_Name,
  SUM(PU.quantity) AS Total_Quantity
FROM courses CO
INNER JOIN purchases PU ON CO.course_id = PU.course_id
GROUP BY CO.course_id, CO.course_name
ORDER BY Total_Quantity DESC
LIMIT 3;
SELECT
  CO.category AS Category,
  ROUND(SUM(PU.quantity * CO.unit_price), 2) AS Total_Revenue,
  COUNT(DISTINCT PU.learner_id) AS Unique_Learners
FROM courses CO
INNER JOIN purchases PU ON CO.course_id = PU.course_id
GROUP BY CO.category
ORDER BY Total_Revenue DESC;
SELECT
  LE.full_name AS Learner_Name,
  COUNT(DISTINCT CO.category) AS Category_Count
FROM learners LE
INNER JOIN purchases PU ON LE.learner_id = PU.learner_id
INNER JOIN courses CO ON PU.course_id = CO.course_id
GROUP BY LE.learner_id, LE.full_name
HAVING COUNT(DISTINCT CO.category) > 1;
SELECT
  CO.course_id AS Course_ID,
  CO.course_name AS Course_Name,
  CO.category AS Category
FROM courses CO
LEFT JOIN purchases PU ON CO.course_id = PU.course_id
WHERE PU.purchase_id IS NULL;
SELECT
  LE.full_name AS Learner_Name,
  ROUND(SUM(PU.quantity * CO.unit_price), 2) AS Total_Spending
FROM learners LE
INNER JOIN purchases PU ON LE.learner_id = PU.learner_id
INNER JOIN courses CO ON PU.course_id = CO.course_id
GROUP BY LE.learner_id, LE.full_name
HAVING SUM(PU.quantity * CO.unit_price) > (
  SELECT AVG(Total_Spent)
  FROM (
    SELECT SUM(PU2.quantity * CO2.unit_price) AS Total_Spent
    FROM purchases PU2
    INNER JOIN courses CO2 ON PU2.course_id = CO2.course_id
    GROUP BY PU2.learner_id
  ) AS Avg_Table
);
SELECT
  CO.course_name AS Course_Name,
  CO.category AS Category,
  CO.unit_price AS Price
FROM courses CO
WHERE CO.unit_price > ANY (
  SELECT CO2.unit_price
  FROM courses CO2
  WHERE CO2.category = 'Beginner'
)
ORDER BY CO.unit_price DESC;
SELECT
  LE.full_name AS Learner_Name,
  LE.country AS Country,
  ROUND(SUM(PU.quantity * CO.unit_price), 2) AS Total_Spending
FROM learners LE
INNER JOIN purchases PU ON LE.learner_id = PU.learner_id
INNER JOIN courses CO ON PU.course_id = CO.course_id
GROUP BY LE.learner_id, LE.full_name, LE.country
HAVING SUM(PU.quantity * CO.unit_price) > (
  SELECT AVG(Country_Total)
  FROM (
    SELECT SUM(PU2.quantity * CO2.unit_price) AS Country_Total
    FROM learners LE2
    INNER JOIN purchases PU2 ON LE2.learner_id = PU2.learner_id
    INNER JOIN courses CO2 ON PU2.course_id = CO2.course_id
    WHERE LE2.country = LE.country
    GROUP BY LE2.learner_id
  ) AS Country_Avg_Table
);
WITH Learner_Spending AS (
  SELECT
    LE.learner_id AS Learner_ID,
    LE.full_name AS Learner_Name,
    ROUND(SUM(PU.quantity * CO.unit_price), 2) AS Total_Spending
  FROM learners LE
  INNER JOIN purchases PU ON LE.learner_id = PU.learner_id
  INNER JOIN courses CO ON PU.course_id = CO.course_id
  GROUP BY LE.learner_id, LE.full_name
)
SELECT
  Learner_Name,
  Total_Spending
FROM Learner_Spending
WHERE Total_Spending > 10000
ORDER BY Total_Spending DESC;
WITH Learner_Spending AS (
  SELECT
    LE.full_name AS Learner_Name,
    ROUND(SUM(PU.quantity * CO.unit_price), 2) AS Total_Spending
  FROM learners LE
  INNER JOIN purchases PU ON LE.learner_id = PU.learner_id
  INNER JOIN courses CO ON PU.course_id = CO.course_id
  GROUP BY LE.learner_id, LE.full_name
)
SELECT
  Learner_Name,
  Total_Spending,
  CASE
    WHEN Total_Spending > 15000 THEN 'HIGH VALUE'
    WHEN Total_Spending >= 8000 THEN 'MEDIUM VALUE'
    ELSE 'LOW VALUE'
  END AS Learner_Category
FROM Learner_Spending
ORDER BY Total_Spending DESC;
SELECT
  CO.course_name AS Course_Name,
  IFNULL(SUM(PU.quantity), 0) AS Total_Purchased
FROM courses CO
LEFT JOIN purchases PU ON CO.course_id = PU.course_id
GROUP BY CO.course_id, CO.course_name;
CREATE VIEW category_performance_view AS
SELECT
  CO.category AS Category,
  ROUND(SUM(PU.quantity * CO.unit_price), 2) AS Total_Revenue,
  COUNT(PU.purchase_id) AS Number_Of_Purchases,
  ROUND(AVG(PU.quantity * CO.unit_price), 2) AS Avg_Revenue_Per_Purchase
FROM courses CO
INNER JOIN purchases PU ON CO.course_id = PU.course_id
GROUP BY CO.category;
SELECT * FROM category_performance_view;