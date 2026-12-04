use ecomm;
SELECT * FROM customer_churn;
SELECT COUNT(*) FROM customer_churn;

-- Data cleaning

-- Impute mean  for the following columns, and round off to the nearest integer if required: WarehouseToHome, HourSpendOnApp, OrderAmountHikeFromlastYear, DaySinceLastOrder.

SELECT
ROUND(AVG(WarehouseToHome)) AS WarehouseToHome_Mean,
ROUND(AVG(HourSpendOnApp)) AS HourSpendOnApp_Mean,
ROUND(AVG(OrderAmountHikeFromlastYear)) AS OrderAmountHike_Mean,
ROUND(AVG(DaySinceLastOrder)) AS DaySinceLastOrder_Mean
FROM customer_churn;

SET SQL_SAFE_UPDATES = 0;

UPDATE customer_churn
SET WarehouseToHome = 16
WHERE WarehouseToHome IS NULL;

UPDATE customer_churn
SET HourSpendOnApp = 3
WHERE HourSpendOnApp IS NULL;

UPDATE customer_churn
SET OrderAmountHikeFromlastYear = 16
WHERE OrderAmountHikeFromlastYear IS NULL;

UPDATE customer_churn
SET DaySinceLastOrder = 5
WHERE DaySinceLastOrder IS NULL;

SELECT
SUM(WarehouseToHome IS NULL),
SUM(HourSpendOnApp IS NULL),
SUM(OrderAmountHikeFromlastYear IS NULL),
SUM(DaySinceLastOrder IS NULL)
FROM customer_churn;


-- Impute mode for the following columns: Tenure, CouponUsed, OrderCount. 


SELECT Tenure, COUNT(*) AS Frequency
FROM customer_churn
WHERE Tenure IS NOT NULL
GROUP BY Tenure
ORDER BY Frequency DESC
LIMIT 1;

SELECT CouponUsed, COUNT(*) AS Frequency
FROM customer_churn
WHERE CouponUsed IS NOT NULL
GROUP BY CouponUsed
ORDER BY Frequency DESC
LIMIT 1;

SELECT OrderCount, COUNT(*) AS Frequency
FROM customer_churn
WHERE OrderCount IS NOT NULL
GROUP BY OrderCount
ORDER BY Frequency DESC
LIMIT 1;

UPDATE customer_churn
SET Tenure = (
    SELECT mode_value
    FROM (
        SELECT Tenure AS mode_value
        FROM customer_churn
        WHERE Tenure IS NOT NULL
        GROUP BY Tenure
        ORDER BY COUNT(*) DESC, Tenure
        LIMIT 1
    ) AS t
)
WHERE Tenure IS NULL;

UPDATE customer_churn
SET CouponUsed = (
    SELECT mode_value
    FROM (
        SELECT CouponUsed AS mode_value
        FROM customer_churn
        WHERE CouponUsed IS NOT NULL
        GROUP BY CouponUsed
        ORDER BY COUNT(*) DESC, CouponUsed
        LIMIT 1
    ) AS t
)
WHERE CouponUsed IS NULL;

UPDATE customer_churn
SET OrderCount = (
    SELECT mode_value
    FROM (
        SELECT OrderCount AS mode_value
        FROM customer_churn
        WHERE OrderCount IS NOT NULL
        GROUP BY OrderCount
        ORDER BY COUNT(*) DESC, OrderCount
        LIMIT 1
    ) AS t
)
WHERE OrderCount IS NULL;

SELECT
SUM(Tenure IS NULL),
SUM(CouponUsed IS NULL),
SUM(OrderCount IS NULL)
FROM customer_churn;

--  Handle outliers in the 'WarehouseToHome' column by deleting rows where the values are greater than 100.

SELECT *FROM customer_churn WHERE WarehouseToHome > 100;

DELETE FROM customer_churn WHERE WarehouseToHome > 100;

SELECT *FROM customer_churn WHERE WarehouseToHome > 100;

SELECT COUNT(*) AS Total_Customers FROM customer_churn;

-- Dealing with Inconsistencies: 

-- Replace occurrences of “Phone” in the 'PreferredLoginDevice' column and “Mobile” in the 'PreferedOrderCat' column with “Mobile Phone” to ensure uniformity.

UPDATE customer_churn
SET PreferredLoginDevice = 'Mobile Phone'
WHERE PreferredLoginDevice = 'Phone';

UPDATE customer_churn
SET PreferedOrderCat = 'Mobile Phone'
WHERE PreferedOrderCat = 'Mobile';

SELECT DISTINCT PreferredLoginDevice
FROM customer_churn;

SELECT DISTINCT PreferedOrderCat
FROM customer_churn;

-- Standardize payment mode values: Replace "COD" with "Cash on Delivery" and "CC" with "Credit Card" in the PreferredPaymentMode column.

UPDATE customer_churn
SET PreferredPaymentMode = 'Cash on Delivery'
WHERE PreferredPaymentMode = 'COD';

UPDATE customer_churn
SET PreferredPaymentMode = 'Credit Card'
WHERE PreferredPaymentMode = 'CC';

SELECT DISTINCT PreferredPaymentMode
FROM customer_churn;


-- Data Transformation

-- Column Renaming: 
-- Rename the column "PreferedOrderCat" to "PreferredOrderCat". 

ALTER TABLE customer_churn RENAME COLUMN PreferedOrderCat TO PreferredOrderCat;
DESCRIBE customer_churn;

--  Rename the column "HourSpendOnApp" to "HoursSpentOnApp".

ALTER TABLE customer_churn
RENAME COLUMN HourSpendOnApp TO HoursSpentOnApp;

DESCRIBE customer_churn;

-- Creating New Columns: 
--  Create a new column named ‘ComplaintReceived’ with values "Yes" if the corresponding value in the ‘Complain’ is 1, and "No" otherwise. 

ALTER TABLE customer_churn ADD COLUMN ComplaintReceived VARCHAR(5);

UPDATE customer_churn
SET ComplaintReceived =
CASE
    WHEN Complain = 1 THEN 'Yes'
    ELSE 'No'
END;

SELECT CustomerID, Complain, ComplaintReceived
FROM customer_churn;

--  Create a new column named 'ChurnStatus'. Set its value to “Churned” if the corresponding value in the 'Churn' column is 1, else assign “Active”.

ALTER TABLE customer_churn
ADD COLUMN ChurnStatus VARCHAR(10);

UPDATE customer_churn
SET ChurnStatus =
CASE
    WHEN Churn = 1 THEN 'Churned'
    ELSE 'Active'
END;

SELECT CustomerID, Churn, ChurnStatus
FROM customer_churn;

-- Column Dropping: 
-- Drop the columns "Churn" and "Complain" from the table.

ALTER TABLE customer_churn DROP COLUMN Churn, DROP COLUMN Complain;
DESCRIBE customer_churn;


-- Data Exploration and Analysis:  

-- Retrieve the count of churned and active customers from the dataset. 
SELECT ChurnStatus, COUNT(*) AS Customer_Count FROM customer_churn GROUP BY ChurnStatus;

-- Display the average tenure and total cashback amount of customers who churned.
SELECT ROUND(AVG(Tenure), 2) AS Average_Tenure, SUM(CashbackAmount) AS Total_Cashback
FROM customer_churn WHERE ChurnStatus = 'Churned';

-- Determine the percentage of churned customers who complained.
SELECT  ROUND((SUM(ComplaintReceived = 'Yes') / COUNT(*)) * 100, 2 ) AS Complaint_Percentage
FROM customer_churn WHERE ChurnStatus = 'Churned';

--  Identify the city tier with the highest number of churned customers whose preferred order category is Laptop & Accessory. 
SELECT CityTier, COUNT(*) AS Customer_Count
FROM customer_churn
WHERE ChurnStatus = 'Churned'
AND PreferredOrderCat = 'Laptop & Accessory'
GROUP BY CityTier
ORDER BY Customer_Count DESC
LIMIT 1;

-- Identify the most preferred payment mode among active customers.
SELECT PreferredPaymentMode, COUNT(*) AS Customer_Count
FROM customer_churn
WHERE ChurnStatus = 'Active'
GROUP BY PreferredPaymentMode
ORDER BY Customer_Count DESC
LIMIT 1;

-- Calculate the total order amount hike from last year for customers who are single and prefer mobile phones for ordering.
SELECT SUM(OrderAmountHikeFromlastYear) AS Total_OrderAmountHike
FROM customer_churn
WHERE MaritalStatus = 'Single'
AND PreferredOrderCat = 'Mobile Phone';

-- Find the average number of devices registered among customers who used UPI as their preferred payment mode.
SELECT ROUND(AVG(NumberOfDeviceRegistered), 2) AS Average_Devices
FROM customer_churn
WHERE PreferredPaymentMode = 'UPI';

-- Determine the city tier with the highest number of customers.
SELECT CityTier, COUNT(*) AS Customer_Count
FROM customer_churn
GROUP BY CityTier
ORDER BY Customer_Count DESC
LIMIT 1;

-- ➢ Identify the gender that utilized the highest number of coupons. 
SELECT Gender, SUM(CouponUsed) AS Total_Coupons
FROM customer_churn
GROUP BY Gender
ORDER BY Total_Coupons DESC
LIMIT 1;

-- List the number of customers and the maximum hours spent on the app in each preferred order category. 
SELECT PreferredOrderCat, COUNT(*) AS NumberOfCustomers, MAX(HoursSpentOnApp) AS MaximumHoursSpent
FROM customer_churn
GROUP BY PreferredOrderCat;

-- Calculate the total order count for customers who prefer using credit cards and have the maximum satisfaction score.
SELECT SUM(OrderCount) AS Total_Order_Count
FROM customer_churn
WHERE PreferredPaymentMode = 'Credit Card'
AND SatisfactionScore = 5;

-- What is the average satisfaction score of customers who have complained? 
SELECT ROUND(AVG(SatisfactionScore), 2) AS Average_Satisfaction_Score
FROM customer_churn
WHERE ComplaintReceived = 'Yes';

-- List the preferred order category among customers who used more than 5 coupons.
SELECT ROUND(AVG(SatisfactionScore), 2) AS Average_Satisfaction_Score
FROM customer_churn
WHERE ComplaintReceived = 'Yes';

-- List the top 3 preferred order categories with the highest average cashback amount. 
SELECT PreferredOrderCat, ROUND(AVG(CashbackAmount), 2) AS Average_Cashback
FROM customer_churn
GROUP BY PreferredOrderCat
ORDER BY Average_Cashback DESC
LIMIT 3;

-- Find the preferred payment modes of customers whose average tenure is 10 months and have placed more than 500 orders. 
SELECT PreferredPaymentMode, AVG(Tenure) AS Average_Tenure, SUM(OrderCount) AS Total_Order_Count
FROM customer_churn
GROUP BY PreferredPaymentMode
HAVING AVG(Tenure) = 10
AND SUM(OrderCount) > 500;

-- Categorize customers based on their distance from the warehouse to home such as 'Very Close Distance' for distances <=5km, 'Close Distance' for <=10km, 'Moderate Distance' for <=15km, and 'Far Distance' for >15km. Then, display the churn status breakdown for each distance category.
SELECT
    CASE
        WHEN WarehouseToHome <= 5 THEN 'Very Close Distance'
        WHEN WarehouseToHome <= 10 THEN 'Close Distance'
        WHEN WarehouseToHome <= 15 THEN 'Moderate Distance'
        ELSE 'Far Distance'
    END AS Distance_Category,
    ChurnStatus,
    COUNT(*) AS Customer_Count
FROM customer_churn
GROUP BY
    Distance_Category,
    ChurnStatus
ORDER BY
    CASE Distance_Category
        WHEN 'Very Close Distance' THEN 1
        WHEN 'Close Distance' THEN 2
        WHEN 'Moderate Distance' THEN 3
        WHEN 'Far Distance' THEN 4
    END;
    
-- List the customer’s order details who are married, live in City Tier-1, and their order counts are more than the average number of orders placed by all customers.
SELECT CustomerID, MaritalStatus, CityTier, OrderCount, PreferredOrderCat, PreferredPaymentMode
FROM customer_churn
WHERE MaritalStatus = 'Married'
AND CityTier = 1
AND OrderCount > (
    SELECT AVG(OrderCount)
    FROM customer_churn
);

-- a) Create a ‘customer_returns’ table in the ‘ecomm’ database and insert the following data: 

USE ecomm;
CREATE TABLE customer_returns (
    ReturnID INT PRIMARY KEY,
    CustomerID INT,
    ReturnDate DATE,
    RefundAmount INT
);

INSERT INTO customer_returns
(ReturnID, CustomerID, ReturnDate, RefundAmount)
VALUES
(1001, 50022, '2023-01-01', 2130),
(1002, 50316, '2023-01-23', 2000),
(1003, 51099, '2023-02-14', 2290),
(1004, 52321, '2023-03-08', 2510),
(1005, 52928, '2023-03-20', 3000),
(1006, 53749, '2023-04-17', 1740),
(1007, 54206, '2023-04-21', 3250),
(1008, 54838, '2023-04-30', 1990);

SELECT *FROM customer_returns;

-- b) Display the return details along with the customer details of those who have churned and have made complaints.
SELECT
    r.ReturnID,
    r.CustomerID,
    r.ReturnDate,
    r.RefundAmount,
    c.*
FROM customer_returns r
INNER JOIN customer_churn c
    ON r.CustomerID = c.CustomerID
WHERE c.ChurnStatus = 'Churned'
AND c.ComplaintReceived = 'Yes';
