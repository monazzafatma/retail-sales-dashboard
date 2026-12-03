CREATE DATABASE IF NOT EXISTS retail_analytics;
USE retail_analytics;
DROP TABLE IF EXISTS sales;
CREATE TABLE sales (
 OrderID VARCHAR(12) PRIMARY KEY, OrderDate DATE NOT NULL, CustomerID VARCHAR(12),
 ProductID VARCHAR(8), ProductName VARCHAR(100), Category VARCHAR(50), SubCategory VARCHAR(50),
 Region VARCHAR(30), City VARCHAR(50), SalesChannel VARCHAR(30), Quantity INT,
 UnitPrice DECIMAL(10,2), DiscountPct DECIMAL(5,2), SalesAmount DECIMAL(12,2),
 CostAmount DECIMAL(12,2), ProfitAmount DECIMAL(12,2),
 INDEX idx_order_date(OrderDate), INDEX idx_category(Category), INDEX idx_region(Region)
);
-- Import data/retail_sales_transactions.csv with MySQL Workbench > Table Data Import Wizard.
-- Executive KPIs
SELECT ROUND(SUM(SalesAmount),2) TotalSales, ROUND(SUM(ProfitAmount),2) TotalProfit,
 SUM(Quantity) UnitsSold, COUNT(DISTINCT OrderID) Orders,
 COUNT(DISTINCT CustomerID) Customers,
 ROUND(100*SUM(ProfitAmount)/NULLIF(SUM(SalesAmount),0),2) ProfitMarginPct
FROM sales;
-- Monthly performance
SELECT DATE_FORMAT(OrderDate,'%Y-%m') Month, ROUND(SUM(SalesAmount),2) Sales,
 ROUND(SUM(ProfitAmount),2) Profit FROM sales
GROUP BY DATE_FORMAT(OrderDate,'%Y-%m') ORDER BY Month;
-- Category and region performance
SELECT Category, SUM(Quantity) Units, ROUND(SUM(SalesAmount),2) Sales,
 ROUND(SUM(ProfitAmount),2) Profit FROM sales GROUP BY Category ORDER BY Sales DESC;
SELECT Region, COUNT(DISTINCT OrderID) Orders, ROUND(SUM(SalesAmount),2) Sales,
 ROUND(SUM(ProfitAmount),2) Profit FROM sales GROUP BY Region ORDER BY Sales DESC;
-- Top products and channel mix
SELECT ProductName, Category, SUM(Quantity) Units, ROUND(SUM(SalesAmount),2) Sales,
 ROUND(SUM(ProfitAmount),2) Profit FROM sales GROUP BY ProductName,Category ORDER BY Sales DESC LIMIT 10;
SELECT SalesChannel, COUNT(*) Orders, ROUND(SUM(SalesAmount),2) Sales
FROM sales GROUP BY SalesChannel ORDER BY Sales DESC;
-- Discount bands
SELECT CASE WHEN DiscountPct=0 THEN 'No discount' WHEN DiscountPct<=0.05 THEN 'Up to 5%'
 WHEN DiscountPct<=0.10 THEN '6-10%' ELSE 'Above 10%' END DiscountBand,
 ROUND(AVG(ProfitAmount/NULLIF(SalesAmount,0))*100,2) AvgLineMarginPct,
 ROUND(SUM(SalesAmount),2) Sales FROM sales GROUP BY DiscountBand ORDER BY Sales DESC;
