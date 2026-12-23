/*
DAY 7 – SET 3: RETAIL RETURNS AND REFUNDS
SQL Server 2025
*/
IF DB_ID('Day7_RetailReturnsDB') IS NULL CREATE DATABASE Day7_RetailReturnsDB;
GO
USE Day7_RetailReturnsDB;
GO
DROP TABLE IF EXISTS Refunds;
DROP TABLE IF EXISTS Returns;
DROP TABLE IF EXISTS Employees;
DROP TABLE IF EXISTS Stores;
DROP TABLE IF EXISTS Customers;
DROP TABLE IF EXISTS Products;
GO
CREATE TABLE Stores(StoreID INT PRIMARY KEY,StoreName VARCHAR(60),Region VARCHAR(40));
CREATE TABLE Employees(EmployeeID INT PRIMARY KEY,EmployeeName VARCHAR(80),ManagerID INT NULL,
 StoreID INT NOT NULL,FOREIGN KEY(ManagerID) REFERENCES Employees(EmployeeID),
 FOREIGN KEY(StoreID) REFERENCES Stores(StoreID));
CREATE TABLE Products(ProductID INT PRIMARY KEY,ProductName VARCHAR(80),Category VARCHAR(50));
CREATE TABLE Customers(CustomerID INT PRIMARY KEY,CustomerName VARCHAR(80),City VARCHAR(50));
CREATE TABLE Returns(ReturnID INT PRIMARY KEY,ProductID INT NOT NULL,CustomerID INT NOT NULL,
 StoreID INT NOT NULL,EmployeeID INT NOT NULL,ReturnDate DATE NOT NULL,Quantity INT NOT NULL CHECK(Quantity>0),
 ReturnReason VARCHAR(80),FOREIGN KEY(ProductID) REFERENCES Products(ProductID),
 FOREIGN KEY(CustomerID) REFERENCES Customers(CustomerID),FOREIGN KEY(StoreID) REFERENCES Stores(StoreID),
 FOREIGN KEY(EmployeeID) REFERENCES Employees(EmployeeID));
CREATE TABLE Refunds(RefundID INT PRIMARY KEY,ReturnID INT NOT NULL UNIQUE,RefundDate DATE NOT NULL,
 RefundAmount DECIMAL(10,2) NOT NULL CHECK(RefundAmount>=0),
 FOREIGN KEY(ReturnID) REFERENCES Returns(ReturnID));
GO
INSERT INTO Stores VALUES
(1,'Chennai Central','South'),(2,'Coimbatore Mall','South'),(3,'Bengaluru Plaza','South'),
(4,'Mumbai Market','West'),(5,'Delhi Square','North');
INSERT INTO Employees VALUES
(1,'Suresh',NULL,1),(2,'Priya',1,1),(3,'Kiran',1,2),(4,'Meena',3,3),(5,'Rohit',3,4);
INSERT INTO Products VALUES
(101,'Wireless Earbuds','Electronics'),(102,'USB Charger','Electronics'),
(103,'Cotton Shirt','Apparel'),(104,'Running Shoes','Footwear'),
(105,'Coffee Maker','Appliances'),(106,'Travel Bottle','Home');
INSERT INTO Customers VALUES
(1,'Asha','Chennai'),(2,'Bharat','Coimbatore'),(3,'Charu','Bengaluru'),
(4,'Dev','Mumbai'),(5,'Esha','Delhi'),(6,'Farhan','Chennai');
INSERT INTO Returns VALUES
(1001,101,1,1,2,'2026-10-05',1,'Defective'),(1002,102,2,2,3,'2026-10-08',2,'Wrong item'),
(1003,103,3,3,4,'2026-10-10',1,'Size issue'),(1004,101,4,4,5,'2026-10-12',1,'Defective'),
(1005,104,1,1,2,'2026-10-15',1,'Comfort issue'),(1006,105,5,5,1,'2026-10-18',1,'Damaged'),
(1007,101,2,2,3,'2026-10-20',1,'Defective'),(1008,106,6,1,2,'2026-10-22',2,'Not required'),
(1009,102,3,3,4,'2026-10-25',1,'Wrong item'),(1010,104,4,4,5,'2026-10-28',1,'Damaged');
INSERT INTO Refunds VALUES
(501,1001,'2026-10-06',3500),(502,1002,'2026-10-09',1800),
(503,1004,'2026-10-13',3500),(504,1005,'2026-10-16',3200),
(505,1006,'2026-10-19',6000),(506,1008,'2026-10-23',1700),
(507,1009,'2026-10-26',1800),(508,1010,'2026-10-29',3200);
GO

-- Ten business questions using joins and self joins.

-- 1. Products with a return rate above 10 percent.
-- The denominator is the sample sales-volume reference recorded for this analysis.
WITH ProductReturnCounts AS(
 SELECT p.ProductID,p.ProductName,COUNT(r.ReturnID) AS ReturnCount
 FROM Products p LEFT JOIN Returns r ON r.ProductID=p.ProductID
 GROUP BY p.ProductID,p.ProductName
)
SELECT ProductID,ProductName,ReturnCount,
 ROUND(100.0*ReturnCount/NULLIF(20.0,0),2) AS ReturnRatePercent
FROM ProductReturnCounts
WHERE 100.0*ReturnCount/20.0>10;

-- 2. Customers with returns but no refund.
SELECT c.CustomerID,c.CustomerName,r.ReturnID,r.ReturnDate
FROM Customers c INNER JOIN Returns r ON r.CustomerID=c.CustomerID
LEFT JOIN Refunds f ON f.ReturnID=r.ReturnID
WHERE f.RefundID IS NULL;

-- 3. Stores with the highest refund value.
SELECT s.StoreID,s.StoreName,SUM(f.RefundAmount) AS TotalRefundValue
FROM Stores s INNER JOIN Returns r ON r.StoreID=s.StoreID
INNER JOIN Refunds f ON f.ReturnID=r.ReturnID
GROUP BY s.StoreID,s.StoreName
HAVING SUM(f.RefundAmount)=(
 SELECT MAX(StoreRefundTotal) FROM
 (SELECT SUM(f2.RefundAmount) AS StoreRefundTotal
  FROM Returns r2 JOIN Refunds f2 ON f2.ReturnID=r2.ReturnID
  GROUP BY r2.StoreID) x
);

-- 4. Employees and their managers (self join).
SELECT e.EmployeeName AS Employee,m.EmployeeName AS Manager
FROM Employees e LEFT JOIN Employees m ON m.EmployeeID=e.ManagerID;

-- 5. Return details with product, customer and store.
SELECT r.ReturnID,p.ProductName,c.CustomerName,s.StoreName,r.ReturnDate,r.Quantity
FROM Returns r INNER JOIN Products p ON p.ProductID=r.ProductID
INNER JOIN Customers c ON c.CustomerID=r.CustomerID
INNER JOIN Stores s ON s.StoreID=r.StoreID;

-- 6. All stores with refund totals, including stores with no refunds.
SELECT s.StoreName,COUNT(f.RefundID) AS RefundCount,COALESCE(SUM(f.RefundAmount),0) AS RefundTotal
FROM Stores s LEFT JOIN Returns r ON r.StoreID=s.StoreID
LEFT JOIN Refunds f ON f.ReturnID=r.ReturnID
GROUP BY s.StoreName;

-- 7. Returns and their refund status.
SELECT r.ReturnID,r.ReturnDate,f.RefundID,f.RefundAmount
FROM Returns r LEFT JOIN Refunds f ON f.ReturnID=r.ReturnID;

-- 8. Products with more than one return.
SELECT p.ProductName,COUNT(r.ReturnID) AS ReturnCount
FROM Products p INNER JOIN Returns r ON r.ProductID=p.ProductID
GROUP BY p.ProductName HAVING COUNT(r.ReturnID)>1;

-- 9. Employees who processed returns in each store.
SELECT e.EmployeeName,s.StoreName,COUNT(r.ReturnID) AS ReturnsProcessed
FROM Employees e INNER JOIN Stores s ON s.StoreID=e.StoreID
LEFT JOIN Returns r ON r.EmployeeID=e.EmployeeID
GROUP BY e.EmployeeName,s.StoreName;

-- 10. Customer return and refund totals.
SELECT c.CustomerName,COUNT(DISTINCT r.ReturnID) AS ReturnCount,
 COALESCE(SUM(f.RefundAmount),0) AS TotalRefund
FROM Customers c LEFT JOIN Returns r ON r.CustomerID=c.CustomerID
LEFT JOIN Refunds f ON f.ReturnID=r.ReturnID
GROUP BY c.CustomerName;

-- IN and NOT IN example.
SELECT CustomerID,CustomerName FROM Customers
WHERE CustomerID IN (SELECT CustomerID FROM Returns);

-- NOT IN NULL pitfall demonstration: if the subquery returns a NULL,
-- NOT IN can evaluate to UNKNOWN and return no rows.
SELECT CustomerID,CustomerName FROM Customers
WHERE CustomerID NOT IN (SELECT CAST(NULL AS INT) UNION SELECT CustomerID FROM Returns);

-- Correct anti-match using NOT EXISTS.
SELECT c.CustomerID,c.CustomerName FROM Customers c
WHERE NOT EXISTS(SELECT 1 FROM Returns r WHERE r.CustomerID=c.CustomerID);

-- ANY: store refund totals greater than at least one other store's total in same region.
WITH StoreTotals AS(
 SELECT s.StoreID,s.StoreName,s.Region,COALESCE(SUM(f.RefundAmount),0) AS RefundTotal
 FROM Stores s LEFT JOIN Returns r ON r.StoreID=s.StoreID
 LEFT JOIN Refunds f ON f.ReturnID=r.ReturnID
 GROUP BY s.StoreID,s.StoreName,s.Region
)
SELECT a.StoreName,a.Region,a.RefundTotal
FROM StoreTotals a
WHERE a.RefundTotal > ANY(
 SELECT b.RefundTotal FROM StoreTotals b
 WHERE b.Region=a.Region AND b.StoreID<>a.StoreID
);

-- ALL: store refund totals greater than or equal to every other store in the same region.
WITH StoreTotals AS(
 SELECT s.StoreID,s.StoreName,s.Region,COALESCE(SUM(f.RefundAmount),0) AS RefundTotal
 FROM Stores s LEFT JOIN Returns r ON r.StoreID=s.StoreID
 LEFT JOIN Refunds f ON f.ReturnID=r.ReturnID
 GROUP BY s.StoreID,s.StoreName,s.Region
)
SELECT a.StoreName,a.Region,a.RefundTotal
FROM StoreTotals a
WHERE a.RefundTotal >= ALL(
 SELECT b.RefundTotal FROM StoreTotals b
 WHERE b.Region=a.Region AND b.StoreID<>a.StoreID
);

-- Nested subquery 1: returns above the average refund value.
SELECT r.ReturnID,r.ReturnDate,f.RefundAmount
FROM Returns r JOIN Refunds f ON f.ReturnID=r.ReturnID
WHERE f.RefundAmount>(SELECT AVG(RefundAmount) FROM Refunds);

-- Nested subquery 2: products with return count above the average product return count.
SELECT p.ProductID,p.ProductName
FROM Products p
WHERE (SELECT COUNT(*) FROM Returns r WHERE r.ProductID=p.ProductID)
>
(SELECT AVG(ProductReturnCount) FROM
 (SELECT COUNT(*) AS ProductReturnCount FROM Returns GROUP BY ProductID) x);
GO
