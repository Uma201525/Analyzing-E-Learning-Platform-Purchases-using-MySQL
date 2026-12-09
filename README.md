# Analyzing E-Learning Platform Purchases Using MySQL

A MySQL analysis project covering database creation, relational schema design, sample data insertion, `JOIN` operations, aggregations, subqueries, Common Table Expressions (CTEs), `CASE` classification, `IFNULL` handling, and SQL views for an e-learning platform (`students_db`).

---

## Database Schema

The project uses three relational tables inside the `students_db` database:

- **`learners`**: Stores learner details (`learner_id`, `full_name`, `country`).
- **`courses`**: Stores course catalog details (`course_id`, `course_name`, `category`, `unit_price`).
- **`purchases`**: Records learner course purchases (`purchase_id`, `learner_id`, `course_id`, `quantity`, `purchase_date`) with foreign keys referencing `learners` and `courses`.

### Schema & Sample Data Setup

```sql
CREATE DATABASE IF NOT EXISTS students_db;
USE students_db;

CREATE TABLE IF NOT EXISTS learners (
    learner_id INT PRIMARY KEY,
    full_name VARCHAR(100),
    country VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS courses (
    course_id INT PRIMARY KEY,
    course_name VARCHAR(100),
    category VARCHAR(100),
    unit_price DECIMAL(10,2)
);

CREATE TABLE IF NOT EXISTS purchases (
    purchase_id INT PRIMARY KEY,
    learner_id INT,
    course_id INT,
    FOREIGN KEY (learner_id) REFERENCES learners (learner_id),
    FOREIGN KEY (course_id) REFERENCES courses (course_id),
    quantity INT,
    purchase_date DATE
);

INSERT INTO learners (learner_id, full_name, country) VALUES
    (111, 'tamil arasan', 'india'),
    (112, 'john paul', 'usa'),
    (113, 'priya dharshini', 'london'),
    (114, 'radha krishnan', 'india'),
    (115, 'sakthi vel', 'singapore');

INSERT INTO courses (course_id, course_name, category, unit_price) VALUES
    (211, 'hr management', 'hr', 55999.00),
    (212, 'sql', 'it', 44999.00),
    (213, 'digital marketing', 'marketing', 33999.00),
    (214, 'tally', 'finance', 22999.00),
    (215, 'python', 'it', 11999.00),
    (216, 'spoken english', 'language', 1999.00);

INSERT INTO purchases (purchase_id, learner_id, course_id, quantity, purchase_date) VALUES
    (301, 111, 211, 1, '2026-01-10'),
    (302, 112, 212, 2, '2026-01-12'),
    (303, 113, 213, 3, '2026-01-14'),
    (304, 114, 214, 4, '2026-02-01'),
    (305, 115, 215, 5, '2026-02-03'),
    (306, 111, 216, 6, '2026-02-05');



SQL Analysis Queries & Outputs

1. Combine Learner, Course, and Purchase Data
Displays learner name, course name, category, quantity, total amount (quantity * unit_price), and purchase date.

SELECT
    l.full_name AS Learner_Name,
    c.course_name AS Course_Name,
    c.category AS Category,
    p.quantity AS Quantity,
    ROUND(p.quantity * c.unit_price, 2) AS Total_Amount,
    p.purchase_date AS Purchase_Date
FROM purchases p
INNER JOIN learners l ON p.learner_id = l.learner_id
INNER JOIN courses c ON p.course_id = c.course_id
ORDER BY Total_Amount DESC;

2. Total Spending per Learner with Country
Calculates total spending per learner along with their country, ordered from highest to lowest spend.
SELECT
    LE.full_name AS Learner_Name,
    LE.country AS Country,
    ROUND(SUM(PU.quantity * CO.unit_price), 2) AS Total_Spending
FROM learners LE
INNER JOIN purchases PU ON LE.learner_id = PU.learner_id
INNER JOIN courses CO ON PU.course_id = CO.course_id
GROUP BY LE.learner_id, LE.full_name, LE.country
ORDER BY Total_Spending DESC;

3. Top 3 Most Purchased Courses by Quantity
Identifies the top three courses based on total units purchased.

SELECT
    CO.course_name AS Course_Name,
    SUM(PU.quantity) AS Total_Quantity
FROM courses CO
INNER JOIN purchases PU ON CO.course_id = PU.course_id
GROUP BY CO.course_id, CO.course_name
ORDER BY Total_Quantity DESC
LIMIT 3;

4. Total Revenue and Unique Learners by Category
Summarizes revenue and distinct learner counts across each course category.

SELECT
    CO.category AS Category,
    ROUND(SUM(PU.quantity * CO.unit_price), 2) AS Total_Revenue,
    COUNT(DISTINCT PU.learner_id) AS Unique_Learners
FROM courses CO
INNER JOIN purchases PU ON CO.course_id = PU.course_id
GROUP BY CO.category
ORDER BY Total_Revenue DESC;

5. Learners Purchasing Across Multiple Categories
Finds learners who have purchased courses from more than one category.

SELECT
    LE.full_name AS Learner_Name,
    COUNT(DISTINCT CO.category) AS Category_Count
FROM learners LE
INNER JOIN purchases PU ON LE.learner_id = PU.learner_id
INNER JOIN courses CO ON PU.course_id = CO.course_id
GROUP BY LE.learner_id, LE.full_name
HAVING COUNT(DISTINCT CO.category) > 1;

6. Courses Never Purchased
Identifies any courses with no matching records in the purchases table.

SELECT
    CO.course_id AS Course_ID,
    CO.course_name AS Course_Name,
    CO.category AS Category
FROM courses CO
LEFT JOIN purchases PU ON CO.course_id = PU.course_id
WHERE PU.purchase_id IS NULL;


7. Learners Spending Above Average Learner Spending
Uses a subquery to compare each learner's total spending against the average learner spend.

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



8. Courses Priced Higher Than Any 'Beginner' Category Course
Filters courses whose unit_price exceeds any course in the 'Beginner' category.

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


9. Learners Spending Above Their Country Average
Compares each learner's spending against the average spending within their own country.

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
        FROM purchases PU2
        INNER JOIN courses CO2 ON PU2.course_id = CO2.course_id
        INNER JOIN learners LE2 ON PU2.learner_id = LE2.learner_id
        WHERE LE2.country = LE.country
        GROUP BY LE2.learner_id
    ) AS Country_Avg
);


10. CTE for Learner Total Spending
Uses a Common Table Expression (Learner_Spending) to calculate and display total spending per learner.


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
    Total_Spending
FROM Learner_Spending
WHERE Total_Spending > 10000
ORDER BY Total_Spending DESC;

11. Learner Value Classification (CASE)
Categorizes learners into HIGH VALUE (> 15,000), MEDIUM VALUE (8,000–15,000), or LOW VALUE (< 8,000).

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

12. Total Quantity Purchased per Course Using IFNULL
Lists every course and replaces NULL purchase totals with 0.

SELECT
    CO.course_name AS Course_Name,
    IFNULL(SUM(PU.quantity), 0) AS Total_Purchased
FROM courses CO
LEFT JOIN purchases PU ON CO.course_id = PU.course_id
GROUP BY CO.course_id, CO.course_name;


13. Category Performance View (category_performance_view)
Creates a reusable view displaying category revenue, purchase count, and average revenue per purchase.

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


Category	/Total_Revenue	/Number_Of_Purchases	/Avg_Revenue_Per_Purchase
hr	        55999.00	              1             	55999.00
it         	149993.00	              2              	74996.50
marketing	  101997.00	              1	              101997.00
finance    	91996.00	              1	              91996.00
language	  11994.00	              1	              11994.00

