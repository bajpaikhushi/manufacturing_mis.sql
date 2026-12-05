-- =====================================================
-- PROJECT: Manufacturing MIS & Production Performance Analysis
-- DATABASE: manufacturing_mis
-- TOOL: MySQL
-- PURPOSE: Manufacturing Business Data Analysis
-- =====================================================

CREATE DATABASE IF NOT EXISTS manufacturing_mis;


USE manufacturing_mis;


CREATE TABLE Customer_Master (
    Customer_ID VARCHAR(10) PRIMARY KEY,
    Customer_Name VARCHAR(100),
    City VARCHAR(50),
    Active_Status VARCHAR(20)
);


CREATE TABLE Product_Master (
    Product_ID VARCHAR(10) PRIMARY KEY,
    Product_Name VARCHAR(100),
    Component_Type VARCHAR(50),
    Material_ID VARCHAR(10),
    Customer_ID VARCHAR(10),
    Standard_Cycle_Time_sec DECIMAL(10,2),
    Standard_Weight_g DECIMAL(10,2),
    Active_Status VARCHAR(20)
);


CREATE TABLE Machine_Master (
    Machine_ID VARCHAR(10) PRIMARY KEY,
    Machine_Name VARCHAR(100),
    Machine_Type VARCHAR(50),
    Capacity_Ton DECIMAL(10,2),
    Standard_Hours_Per_Day DECIMAL(10,2),
    Active_Status VARCHAR(20)
);


CREATE TABLE Material_Master (
    Material_ID VARCHAR(10) PRIMARY KEY,
    Material_Name VARCHAR(100),
    Unit VARCHAR(20),
    Reorder_Level_Kg DECIMAL(10,2),
    Supplier VARCHAR(100)
);


CREATE TABLE Employee_Master (
    Employee_ID VARCHAR(10) PRIMARY KEY,
    Employee_Name VARCHAR(100),
    Department VARCHAR(50),
    Role VARCHAR(50)
);


CREATE TABLE Production (
    Production_ID VARCHAR(15) PRIMARY KEY,
    Date DATE,
    Shift VARCHAR(20),
    Machine_ID VARCHAR(10),
    Product_ID VARCHAR(10),
    Operator_ID VARCHAR(10),
    Target_Qty INT,
    Produced_Qty INT,
    Good_Qty INT,
    Rejection_Qty INT,
    Production_Hours DECIMAL(10,2)
);


CREATE TABLE Quality (
    Quality_ID VARCHAR(15) PRIMARY KEY,
    Date DATE,
    Production_ID VARCHAR(15),
    Product_ID VARCHAR(10),
    Machine_ID VARCHAR(10),
    Defect_Type VARCHAR(100),
    Rejection_Qty INT,
    Rework_Qty INT,
    Scrap_Qty INT,
    Inspector_ID VARCHAR(10)
);


CREATE TABLE Downtime (
    Downtime_ID VARCHAR(15) PRIMARY KEY,
    Date DATE,
    Machine_ID VARCHAR(10),
    Shift VARCHAR(20),
    Start_Time TIME,
    End_Time TIME,
    Duration_Min INT,
    Downtime_Category VARCHAR(50),
    Reason VARCHAR(150)
);


CREATE TABLE Inventory (
    Inventory_ID VARCHAR(15) PRIMARY KEY,
    Date DATE,
    Material_ID VARCHAR(10),
    Material_Name VARCHAR(100),
    Opening_Stock_Kg DECIMAL(10,2),
    Received_Kg DECIMAL(10,2),
    Consumed_Kg DECIMAL(10,2),
    Closing_Stock_Kg DECIMAL(10,2),
    Reorder_Level_Kg DECIMAL(10,2)
);


CREATE TABLE Orders (
    Order_ID VARCHAR(15) PRIMARY KEY,
    Order_Date DATE,
    Customer_ID VARCHAR(10),
    Product_ID VARCHAR(10),
    Order_Qty INT,
    Required_Date DATE,
    Order_Status VARCHAR(30)
);


CREATE TABLE Dispatch (
    Dispatch_ID VARCHAR(15) PRIMARY KEY,
    Dispatch_Date DATE,
    Order_ID VARCHAR(15),
    Customer_ID VARCHAR(10),
    Product_ID VARCHAR(10),
    Dispatch_Qty INT,
    Transport_Mode VARCHAR(30)
);


CREATE TABLE manpower (
    employee_id VARCHAR(20),
    employee_name VARCHAR(100),
    department VARCHAR(50),
    designation VARCHAR(50),
    shift VARCHAR(20),
    joining_date DATE,
    employment_type VARCHAR(30)
);


CREATE TABLE manpower (
    employee_id VARCHAR(20),
    date DATE,
    department VARCHAR(50),
    shift VARCHAR(20),
    attendance VARCHAR(20),
    overtime_hours DECIMAL(5,2)
);

-- =====================================================
-- SECTION 1: DATABASE AND TABLE VERIFICATION
-- =====================================================


SHOW TABLES;

SELECT * FROM orders;

SHOW DATABASES;

SELECT * FROM customer_master;



-- =====================================================
-- SECTION 2: BASIC BUSINESS ANALYSIS
-- =====================================================

SELECT COUNT(*) AS total_orders
FROM orders;

SELECT SUM(Order_Qty) AS Total_Order_Qty
FROM Orders;

SELECT Customer_ID, SUM(Order_Qty) AS Total_Order_Qty
FROM Orders
GROUP BY Customer_ID
ORDER BY Total_Order_Qty DESC;

SELECT 
    c.Customer_Name,
    SUM(o.Order_Qty) AS Total_Order_Qty
FROM Orders o
JOIN Customer_Master c
    ON o.Customer_ID = c.Customer_ID
GROUP BY c.Customer_Name
ORDER BY Total_Order_Qty DESC;

SELECT 
    SUM(Target_Qty) AS Total_Target,
    SUM(Produced_Qty) AS Total_Produced,
    SUM(Good_Qty) AS Total_Good,
    SUM(Rejection_Qty) AS Total_Rejection
FROM Production;


SELECT 
    Machine_ID,
    SUM(Produced_Qty) AS Total_Produced,
    SUM(Rejection_Qty) AS Total_Rejection
FROM Production
GROUP BY Machine_ID
ORDER BY Total_Rejection DESC;

SELECT 
    Machine_ID,
    SUM(Produced_Qty) AS Total_Produced,
    SUM(Rejection_Qty) AS Total_Rejection,
    ROUND(
        SUM(Rejection_Qty) * 100.0 / SUM(Produced_Qty), 
        2
    ) AS Rejection_Rate_Percent
FROM Production
GROUP BY Machine_ID
ORDER BY Rejection_Rate_Percent DESC;

SELECT 
    Defect_Type,
    SUM(Rejection_Qty) AS Total_Rejection
FROM Quality
GROUP BY Defect_Type
ORDER BY Total_Rejection DESC;

SELECT 
    Machine_ID,
    SUM(Rejection_Qty) AS Warpage_Rejection
FROM Quality
WHERE Defect_Type = 'Warpage'
GROUP BY Machine_ID
ORDER BY Warpage_Rejection DESC;

SELECT 
    Downtime_Category,
    SUM(Duration_Min) AS Total_Downtime_Min
FROM Downtime
GROUP BY Downtime_Category
ORDER BY Total_Downtime_Min DESC;

SELECT
    Material_ID,
    Material_Name,
    Closing_Stock_Kg,
    Reorder_Level_Kg
FROM Inventory
WHERE Closing_Stock_Kg < Reorder_Level_Kg
ORDER BY Closing_Stock_Kg;

SELECT MAX(Date) AS Latest_Inventory_Date
FROM Inventory;

SELECT
    Material_ID,
    Material_Name,
    Closing_Stock_Kg,
    Reorder_Level_Kg
FROM Inventory
WHERE Date = '2026-09-28'
ORDER BY Closing_Stock_Kg;

SELECT
    o.Order_ID,
    o.Order_Qty,
    COALESCE(SUM(d.Dispatch_Qty), 0) AS Dispatched_Qty,
    o.Order_Qty - COALESCE(SUM(d.Dispatch_Qty), 0) AS Pending_Qty
FROM Orders o
LEFT JOIN Dispatch d
    ON o.Order_ID = d.Order_ID
GROUP BY o.Order_ID, o.Order_Qty
ORDER BY Pending_Qty DESC;

SELECT
    Attendance,
    COUNT(*) AS Attendance_Count,
    SUM(Overtime_Hours) AS Total_Overtime_Hours
FROM Manpower
GROUP BY Attendance;


-- =====================================================
-- SECTION 3: PRODUCTION PERFORMANCE ANALYSIS
-- =====================================================

USE manufacturing_mis;

SELECT
    SUM(Target_Qty) AS Total_Target,
    SUM(Produced_Qty) AS Total_Produced,

    ROUND(
        SUM(Produced_Qty) * 100.0 /
        NULLIF(SUM(Target_Qty), 0),
        2
    ) AS Production_Achievement_Percent,

    SUM(Target_Qty) - SUM(Produced_Qty)
    AS Production_Shortfall

FROM Production;


-- =====================================================
-- SECTION 4: ADVANCED PRODUCTION ANALYSIS
-- =====================================================

SELECT
    CASE
        WHEN Produced_Qty >= Target_Qty
        THEN 'Target Achieved'
        ELSE 'Below Target'
    END AS Production_Status,

    COUNT(*) AS Total_Records,

    SUM(Target_Qty) AS Total_Target,

    SUM(Produced_Qty) AS Total_Produced

FROM Production

GROUP BY Production_Status;

SELECT
    Machine_ID,
    SUM(Target_Qty) AS Total_Target,
    SUM(Produced_Qty) AS Total_Produced,

    ROUND(
        SUM(Produced_Qty) * 100.0 /
        NULLIF(SUM(Target_Qty), 0),
        2
    ) AS Achievement_Percentage

FROM Production

GROUP BY Machine_ID

ORDER BY Achievement_Percentage DESC;


SELECT
    Machine_ID,
    ROUND(
        SUM(Produced_Qty) * 100.0 /
        NULLIF(SUM(Target_Qty), 0),
        2
    ) AS Achievement_Percentage

FROM Production

GROUP BY Machine_ID

HAVING Achievement_Percentage < (
    SELECT AVG(Machine_Achievement)
    FROM (
        SELECT
            SUM(Produced_Qty) * 100.0 /
            NULLIF(SUM(Target_Qty), 0) AS Machine_Achievement
        FROM Production
        GROUP BY Machine_ID
    ) AS Machine_Summary
)

ORDER BY Achievement_Percentage ASC;


SELECT
    DATE_FORMAT(Date, '%Y-%m') AS Production_Month,

    SUM(Target_Qty) AS Total_Target,

    SUM(Produced_Qty) AS Total_Produced,

    SUM(Good_Qty) AS Total_Good_Production,

    SUM(Rejection_Qty) AS Total_Rejection,

    ROUND(
        SUM(Produced_Qty) * 100.0 /
        NULLIF(SUM(Target_Qty), 0),
        2
    ) AS Achievement_Percentage

FROM Production

GROUP BY DATE_FORMAT(Date, '%Y-%m')

ORDER BY Production_Month;

SELECT
    DATE_FORMAT(Date, '%Y-%m') AS Production_Month,

    SUM(Produced_Qty) AS Total_Produced,

    SUM(Rejection_Qty) AS Total_Rejection,

    ROUND(
        SUM(Rejection_Qty) * 100.0 /
        NULLIF(SUM(Produced_Qty), 0),
        2
    ) AS Rejection_Percentage

FROM Production

GROUP BY DATE_FORMAT(Date, '%Y-%m')

ORDER BY Rejection_Percentage DESC;


SELECT
    Defect_Type,
    SUM(Rejection_Qty) AS Total_Rejection,

    SUM(Scrap_Qty) AS Total_Scrap,

    SUM(Rework_Qty) AS Total_Rework

FROM Quality

GROUP BY Defect_Type

ORDER BY Total_Rejection DESC

LIMIT 5;



SELECT
    Machine_ID,

    SUM(Duration_Min) AS Total_Downtime_Minutes,

    ROUND(SUM(Duration_Min) / 60, 2) AS Total_Downtime_Hours,

    COUNT(*) AS Downtime_Incidents

FROM Downtime

GROUP BY Machine_ID

ORDER BY Total_Downtime_Minutes DESC;

SELECT
    Downtime_Category,

    COUNT(*) AS Total_Incidents,

    SUM(Duration_Min) AS Total_Downtime_Minutes,

    ROUND(SUM(Duration_Min) / 60, 2) AS Total_Downtime_Hours,

    ROUND(
        SUM(Duration_Min) * 100.0 /
        (SELECT SUM(Duration_Min) FROM Downtime),
        2
    ) AS Downtime_Percentage

FROM Downtime

GROUP BY Downtime_Category

ORDER BY Total_Downtime_Minutes DESC;

SELECT
    Material_ID,
    Material_Name,
    Closing_Stock_Kg,
    Reorder_Level_Kg,

    CASE
        WHEN Closing_Stock_Kg < Reorder_Level_Kg
        THEN 'Below Reorder Level'
        ELSE 'Sufficient Stock'
    END AS Stock_Status,

    ROUND(
        Reorder_Level_Kg - Closing_Stock_Kg,
        2
    ) AS Stock_Shortage_Kg

FROM Inventory

WHERE Date = (
    SELECT MAX(Date)
    FROM Inventory
)

ORDER BY Stock_Shortage_Kg DESC;

SELECT
    Material_ID,
    Material_Name,

    SUM(Consumed_Kg) AS Total_Consumption_Kg,

    SUM(Received_Kg) AS Total_Received_Kg,

    ROUND(
        SUM(Consumed_Kg) * 100.0 /
        NULLIF(SUM(Received_Kg), 0),
        2
    ) AS Consumption_Percentage

FROM Inventory

GROUP BY Material_ID, Material_Name

ORDER BY Total_Consumption_Kg DESC;


-- =====================================================
-- SECTION 5: CUSTOMER AND ORDER ANALYSIS
-- =====================================================


SELECT
    c.Customer_ID,
    c.Customer_Name,
    COUNT(o.Order_ID) AS Total_Orders,
    SUM(o.Order_Qty) AS Total_Order_Quantity

FROM Customer_Master c

INNER JOIN Orders o
    ON c.Customer_ID = o.Customer_ID

GROUP BY
    c.Customer_ID,
    c.Customer_Name

ORDER BY Total_Order_Quantity DESC;




SELECT
    o.Customer_ID,
    c.Customer_Name,

    SUM(o.Order_Qty) AS Total_Order_Qty,

    SUM(COALESCE(d.Dispatched_Qty, 0)) AS Total_Dispatched_Qty,

    SUM(o.Order_Qty) -
    SUM(COALESCE(d.Dispatched_Qty, 0)) AS Pending_Qty,

    ROUND(
        SUM(COALESCE(d.Dispatched_Qty, 0)) * 100.0 /
        NULLIF(SUM(o.Order_Qty), 0),
        2
    ) AS Fulfilment_Percentage

FROM Orders o

INNER JOIN Customer_Master c
    ON o.Customer_ID = c.Customer_ID

LEFT JOIN (
    SELECT
        Order_ID,
        SUM(Dispatch_Qty) AS Dispatched_Qty
    FROM Dispatch
    GROUP BY Order_ID
) d
    ON o.Order_ID = d.Order_ID

GROUP BY
    o.Customer_ID,
    c.Customer_Name

ORDER BY Fulfilment_Percentage DESC;




SELECT
    SUM(o.Order_Qty) AS Total_Order_Qty,

    SUM(COALESCE(d.Dispatched_Qty, 0))
        AS Total_Dispatched_Qty,

    SUM(o.Order_Qty) -
    SUM(COALESCE(d.Dispatched_Qty, 0))
        AS Total_Pending_Qty,

    ROUND(
        SUM(COALESCE(d.Dispatched_Qty, 0)) * 100.0 /
        NULLIF(SUM(o.Order_Qty), 0),
        2
    ) AS Overall_Fulfilment_Percentage

FROM Orders o

LEFT JOIN (
    SELECT
        Order_ID,
        SUM(Dispatch_Qty) AS Dispatched_Qty
    FROM Dispatch
    GROUP BY Order_ID
) d
    ON o.Order_ID = d.Order_ID;
    
   
   
-- =====================================================
-- SECTION 6: WORKFORCE ANALYSIS
-- =====================================================
   
   SELECT
    department,

    COUNT(*) AS Total_Records,

    SUM(
        CASE
            WHEN attendance = 'Present' THEN 1
            ELSE 0
        END
    ) AS Present_Days,

    SUM(
        CASE
            WHEN attendance = 'Absent' THEN 1
            ELSE 0
        END
    ) AS Absent_Days,

    ROUND(
        SUM(
            CASE
                WHEN attendance = 'Present' THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS Attendance_Percentage

FROM manpower

GROUP BY department

ORDER BY Attendance_Percentage DESC;



SELECT
    department,

    COUNT(*) AS Total_Records,

    ROUND(SUM(overtime_hours), 2)
        AS Total_Overtime_Hours,

    ROUND(AVG(overtime_hours), 2)
        AS Average_Overtime_Hours,

    COUNT(
        CASE
            WHEN overtime_hours > 0 THEN 1
        END
    ) AS Overtime_Records

FROM manpower

GROUP BY department

ORDER BY Total_Overtime_Hours DESC;


-- =====================================================
-- SECTION 7: WINDOW FUNCTIONS AND CTE
-- =====================================================

SELECT
    Machine_ID,

    SUM(Target_Qty) AS Total_Target,

    SUM(Produced_Qty) AS Total_Produced,

    ROUND(
        SUM(Produced_Qty) * 100.0 /
        NULLIF(SUM(Target_Qty), 0),
        2
    ) AS Achievement_Percentage,

    RANK() OVER (
        ORDER BY SUM(Produced_Qty) DESC
    ) AS Production_Rank

FROM Production

GROUP BY Machine_ID;

WITH Monthly_Production AS (
    SELECT
        DATE_FORMAT(Date, '%Y-%m') AS Production_Month,

        SUM(Target_Qty) AS Total_Target,

        SUM(Produced_Qty) AS Total_Produced,

        SUM(Good_Qty) AS Total_Good,

        SUM(Rejection_Qty) AS Total_Rejection

    FROM Production

    GROUP BY DATE_FORMAT(Date, '%Y-%m')
)

SELECT
    Production_Month,
    Total_Target,
    Total_Produced,
    Total_Good,
    Total_Rejection,

    ROUND(
        Total_Produced * 100.0 /
        NULLIF(Total_Target, 0),
        2
    ) AS Achievement_Percentage

FROM Monthly_Production

ORDER BY Achievement_Percentage DESC;



-- =====================================================
-- SECTION 8: FINAL MANUFACTURING KPI SUMMARY
-- =====================================================


SELECT
    (SELECT COUNT(*)
     FROM Production) AS Production_Records,

    (SELECT SUM(Target_Qty)
     FROM Production) AS Total_Target,

    (SELECT SUM(Produced_Qty)
     FROM Production) AS Total_Produced,

    (SELECT SUM(Good_Qty)
     FROM Production) AS Total_Good_Production,

    (SELECT SUM(Rejection_Qty)
     FROM Production) AS Total_Rejection,

    (SELECT ROUND(
        SUM(Good_Qty) * 100.0 /
        NULLIF(SUM(Produced_Qty), 0), 2)
     FROM Production) AS Good_Production_Percentage,

    (SELECT ROUND(
        SUM(Produced_Qty) * 100.0 /
        NULLIF(SUM(Target_Qty), 0), 2)
     FROM Production) AS Target_Achievement_Percentage,

    (SELECT ROUND(SUM(Duration_Min) / 60, 2)
     FROM Downtime) AS Total_Downtime_Hours,

    (SELECT SUM(Consumed_Kg)
     FROM Inventory) AS Total_Material_Consumption_Kg,

    (SELECT SUM(Order_Qty)
     FROM Orders) AS Total_Order_Quantity,

    (SELECT SUM(Dispatch_Qty)
     FROM Dispatch) AS Total_Dispatched_Quantity,

    (SELECT ROUND(
        SUM(Dispatch_Qty) * 100.0 /
        NULLIF((SELECT SUM(Order_Qty) FROM Orders), 0),
        2)
     FROM Dispatch) AS Order_Fulfilment_Percentage;
     
     
     
 -- =====================================================
-- SECTION 9: DATA IMPORT INFORMATION
-- =====================================================

-- Data was imported into MySQL tables using
-- MySQL Workbench Table Data Import Wizard.
--
-- CSV files included:
-- Customer_Master
-- Product_Master
-- Machine_Master
-- Material_Master
-- Employee_Master
-- Production
-- Quality
-- Downtime
-- Inventory
-- Orders
-- Dispatch
-- Manpower    
