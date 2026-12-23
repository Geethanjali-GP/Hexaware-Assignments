/*
DAY 6 – SET 1: RETAIL SALES REPORTING
Assumed tables:
Customers(CustomerID, FirstName, LastName, City)
Products(ProductID, ProductName, CategoryID, UnitPrice)
Categories(CategoryID, CategoryName)
Orders(OrderID, CustomerID, OrderDate)
OrderItems(OrderItemID, OrderID, ProductID, Quantity, UnitPrice)
Payments(PaymentID, OrderID, PaymentDate, Amount, PaymentStatus)
*/
-- 1. Top five products by revenue
SELECT TOP 5 p.ProductID, p.ProductName,
       SUM(oi.Quantity * oi.UnitPrice) AS TotalRevenue
FROM OrderItems oi JOIN Products p ON p.ProductID = oi.ProductID
GROUP BY p.ProductID, p.ProductName
ORDER BY TotalRevenue DESC;

-- 2. Month-wise sales
SELECT FORMAT(o.OrderDate,'yyyy-MM') AS SalesMonth,
       ROUND(SUM(oi.Quantity * oi.UnitPrice),2) AS MonthlySales
FROM Orders o JOIN OrderItems oi ON oi.OrderID = o.OrderID
GROUP BY FORMAT(o.OrderDate,'yyyy-MM')
ORDER BY SalesMonth;

-- 3. Customers with more than three orders
SELECT c.CustomerID, CONCAT(c.FirstName,' ',c.LastName) AS CustomerName,
       COUNT(*) AS OrderCount
FROM Customers c JOIN Orders o ON o.CustomerID = c.CustomerID
GROUP BY c.CustomerID,c.FirstName,c.LastName
HAVING COUNT(*) > 3;

-- 4. Average basket value per city
WITH Basket AS (
 SELECT o.OrderID,c.City,SUM(oi.Quantity*oi.UnitPrice) AS BasketValue
 FROM Orders o JOIN Customers c ON c.CustomerID=o.CustomerID
 JOIN OrderItems oi ON oi.OrderID=o.OrderID
 GROUP BY o.OrderID,c.City
)
SELECT City,ROUND(AVG(BasketValue),2) AS AverageBasketValue
FROM Basket GROUP BY City ORDER BY AverageBasketValue DESC;

-- 5. Orders without payment
SELECT o.OrderID,o.CustomerID,o.OrderDate
FROM Orders o LEFT JOIN Payments p ON p.OrderID=o.OrderID
WHERE p.PaymentID IS NULL;

-- 6. Customers with no orders
SELECT c.CustomerID,CONCAT(c.FirstName,' ',c.LastName) AS CustomerName
FROM Customers c LEFT JOIN Orders o ON o.CustomerID=c.CustomerID
WHERE o.OrderID IS NULL;

-- 7. Product-category revenue share
WITH R AS (
 SELECT c.CategoryName,SUM(oi.Quantity*oi.UnitPrice) AS Revenue
 FROM Categories c JOIN Products p ON p.CategoryID=c.CategoryID
 JOIN OrderItems oi ON oi.ProductID=p.ProductID
 GROUP BY c.CategoryName
)
SELECT CategoryName,Revenue,
 ROUND(100.0*Revenue/NULLIF(SUM(Revenue) OVER(),0),2) AS RevenueSharePercent
FROM R ORDER BY Revenue DESC;

-- 8. Day with highest sales
SELECT TOP 1 CAST(o.OrderDate AS date) AS SalesDay,
 ROUND(SUM(oi.Quantity*oi.UnitPrice),2) AS DailySales
FROM Orders o JOIN OrderItems oi ON oi.OrderID=o.OrderID
GROUP BY CAST(o.OrderDate AS date)
ORDER BY DailySales DESC;

-- Customer-friendly formatted order output
SELECT UPPER(CONCAT(c.FirstName,' ',c.LastName)) AS CustomerDisplayName,
 CONCAT('Order #',o.OrderID,' | ',FORMAT(o.OrderDate,'dd-MMM-yyyy')) AS OrderLabel,
 DATEDIFF(DAY,o.OrderDate,GETDATE()) AS DaysSinceOrder,
 FORMAT(o.OrderDate,'MMMM yyyy') AS OrderMonth,
 ROUND(SUM(oi.Quantity*oi.UnitPrice),2) AS FormattedOrderValue
FROM Customers c JOIN Orders o ON o.CustomerID=c.CustomerID
JOIN OrderItems oi ON oi.OrderID=o.OrderID
GROUP BY c.FirstName,c.LastName,o.OrderID,o.OrderDate;

-- NULL example: for Amount values 100, NULL, 300:
-- COUNT(*) = 3; COUNT(Amount) = 2; AVG(Amount) = 200.
-- COUNT(*) counts rows; COUNT(column) and AVG(column) ignore NULL.
