# sql-end-module-assignment
# E-Commerce Customer Churn Analysis using MySQL

## Project Overview
This project focuses on analyzing e-commerce customer churn using MySQL. The objective is to understand customer behavior, identify factors associated with customer churn, and explore purchasing patterns through SQL queries.

## Project Objectives
- Clean and preprocess the customer churn dataset.
- Handle missing values and outliers.
- Standardize inconsistent data.
- Transform existing columns and create new columns.
- Perform data exploration and analysis using SQL.
- Analyze customer returns and complaints.

## Tools & Technologies
- **Database:** MySQL
- **IDE:** MySQL Workbench
- **Language:** SQL

## Dataset Description
The dataset contains e-commerce customer information, including:

- Customer ID
- Churn status
- Tenure
- Gender
- City Tier
- Preferred Payment Mode
- Preferred Order Category
- Satisfaction Score
- Coupon Used
- Order Count
- Cashback Amount
- Warehouse-to-Home Distance

## Project Workflow

### 1. Data Cleaning
- Handled missing values using mean imputation.
- Handled missing values using mode imputation.
- Removed outliers from the `WarehouseToHome` column.
- Standardized login device and order category values.
- Standardized payment mode values.

### 2. Data Transformation
- Renamed columns for consistency.
- Created `ComplaintReceived` column.
- Created `ChurnStatus` column.
- Dropped the original `Churn` and `Complain` columns.

### 3. Data Exploration and Analysis
Performed SQL analysis using:
- SELECT statements
- WHERE conditions
- GROUP BY and ORDER BY
- Aggregate functions (SUM, AVG, COUNT, MAX)
- Subqueries
- CASE statements
- HAVING clause
- INNER JOIN

Analyzed customer churn, coupon usage, payment preferences, order patterns, satisfaction scores, cashback amounts, and warehouse distance categories.

### 4. Customer Returns Analysis
- Created a `customer_returns` table.
- Inserted customer return records.
- Used INNER JOIN to combine return details with customer information.
- Identified customers who had churned and submitted complaints.

## Key SQL Concepts Learned
- Data Cleaning
- Data Manipulation
- Aggregate Functions
- Grouping and Filtering
- Subqueries
- Conditional Statements
- Table Joins

## Conclusion
This project provided practical experience in SQL-based data cleaning, data transformation, and exploratory data analysis. It helped develop an understanding of customer behavior, churn patterns, and purchasing trends in an e-commerce business.

## Author
**Aswathi**

