# Manufacturing MIS & Production Performance Analysis using MySQL

## Project Overview

This project focuses on analysing manufacturing operations using MySQL. It explores key business areas such as production performance, quality control, machine downtime, inventory management, customer orders, dispatch operations, and manpower management.

The objective is to transform manufacturing data into meaningful business insights using SQL queries and support data-driven operational decision-making.

## Business Objectives

- Monitor production targets and actual production.
- Evaluate machine-wise production and rejection performance.
- Identify major quality defects.
- Analyse machine downtime and production losses.
- Monitor inventory levels and material availability.
- Evaluate customer orders and pending dispatch quantities.
- Analyse employee attendance and overtime patterns.

## Tools & Technologies

- **Database:** MySQL
- **SQL Environment:** MySQL Workbench
- **Version Control:** Git and GitHub
- **Data Format:** CSV

## Database Structure

The database `manufacturing_mis` contains 12 tables:

| No. | Table Name | Purpose |
|---|---|---|
| 1 | Customer_Master | Customer information |
| 2 | Product_Master | Product specifications |
| 3 | Machine_Master | Machine details and capacity |
| 4 | Material_Master | Raw material information |
| 5 | Employee_Master | Employee information |
| 6 | Production | Production records |
| 7 | Quality | Quality inspection and rejection records |
| 8 | Downtime | Machine downtime records |
| 9 | Inventory | Material stock and consumption |
| 10 | Orders | Customer order information |
| 11 | Dispatch | Finished goods dispatch records |
| 12 | Manpower | Employee attendance and overtime |

## Business Questions Analysed

### Production Analysis
- What is the total production target versus actual production?
- Which machines have the highest production quantities?
- What is the overall production rejection rate?
- How does actual production compare with the target?

### Quality Analysis
- Which machines have the highest rejection rates?
- Which defect types contribute most to product rejection?
- How many products are rejected, reworked, or scrapped?

### Downtime Analysis
- Which downtime categories cause the most production loss?
- Which machines experience higher downtime?

### Inventory Analysis
- Which materials are below their reorder levels?
- What is the latest available inventory position?

### Order & Dispatch Analysis
- Which customers have the highest order quantities?
- How much order quantity is pending for dispatch?
- What are the customer-wise order patterns?

### Manpower Analysis
- What are the department-wise attendance patterns?
- How many overtime hours are recorded?
- How does manpower availability vary across shifts?

## Preliminary Production Findings

Based on the current production dataset:

| Metric | Result |
|---|---:|
| Total Production Records | 2,650 |
| Total Production Target | 2,784,678 |
| Total Actual Production | 2,642,156 |
| Total Good Production | 2,576,090 |
| Total Rejections | 66,066 |
| Good Production Percentage | 97.50% |

These results provide an initial overview of production performance and quality outcomes.

## SQL Concepts Used

- SELECT, WHERE, ORDER BY
- COUNT(), SUM(), MAX()
- GROUP BY
- INNER JOIN and LEFT JOIN
- COALESCE()
- ROUND()
- NULLIF()
- Aggregate functions
- Data analysis using multiple related tables

## Repository Files

- `manufacturing_mis.sql` – SQL database and analysis queries.
- CSV files – Data exports for all 12 database tables.
- `README.md` – Project documentation.

## How to Run the Project

1. Download or clone this GitHub repository.
2. Open MySQL Workbench.
3. Execute the SQL script `manufacturing_mis.sql`.
4. Select the `manufacturing_mis` database.
5. Run the analysis queries to explore manufacturing performance.

## Project Status

**In Progress**

Further analysis will include CASE statements, subqueries, Common Table Expressions (CTEs), and window functions to develop more advanced manufacturing performance insights.

## Author

Aspiring Data Analyst | SQL | Excel | Power BI | Manufacturing Analytics
