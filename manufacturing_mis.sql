CREATE DATABASE manufacturing_mis;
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


SHOW TABLES;
SELECT * FROM orders;

SHOW DATABASES;
SELECT * FROM customer_master;

DROP TABLE manpower;

CREATE TABLE manpower (
    employee_id VARCHAR(20),
    date DATE,
    department VARCHAR(50),
    shift VARCHAR(20),
    attendance VARCHAR(20),
    overtime_hours DECIMAL(5,2)
);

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