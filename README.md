# Manufacturing MIS & Production Performance Analysis

## 📌 Project Overview
This project focuses on analysing manufacturing operations using MySQL. It aims to understand production performance, quality control, machine downtime, inventory management, customer orders, dispatch and manpower.

The objective is to use SQL queries to extract meaningful business insights and support data-driven decision-making in manufacturing operations.

## 🛠️ Tools & Technologies
- MySQL
- MySQL Workbench
- SQL

## 🗂️ Database Structure
The database `manufacturing_mis` contains 12 tables:

1. Customer_Master
2. Product_Master
3. Machine_Master
4. Material_Master
5. Employee_Master
6. Production
7. Quality
8. Downtime
9. Inventory
10. Orders
11. Dispatch
12. Manpower

## 📊 Business Questions Analysed

- What is the total number of customer orders?
- Which customers have the highest order quantities?
- What is the total production target versus actual production?
- Which machines have the highest rejection rates?
- Which defect types contribute most to product rejection?
- Which downtime categories cause the most production loss?
- Which materials are below their reorder levels?
- How much order quantity is pending for dispatch?
- What are the manpower attendance and overtime patterns?

## 💻 SQL Concepts Used
- SELECT, WHERE and ORDER BY
- COUNT(), SUM() and MAX()
- GROUP BY
- INNER JOIN and LEFT JOIN
- COALESCE()
- ROUND()
- NULLIF()

## 📈 Project Status
In Progress

Additional analysis using CASE statements, subqueries, CTEs and window functions will be added as the project develops.
