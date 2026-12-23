/*
DAY 7 – SET 1: LOGISTICS SHIPMENT ANALYSIS
SQL Server 2025
*/

IF DB_ID('Day7_LogisticsDB') IS NULL CREATE DATABASE Day7_LogisticsDB;
GO
USE Day7_LogisticsDB;
GO

DROP TABLE IF EXISTS DeliveryEvents;
DROP TABLE IF EXISTS Shipments;
DROP TABLE IF EXISTS Employees;
DROP TABLE IF EXISTS Customers;
DROP TABLE IF EXISTS Carriers;
DROP TABLE IF EXISTS Hubs;
GO

CREATE TABLE Hubs (
    HubID INT PRIMARY KEY,
    HubName VARCHAR(60) NOT NULL,
    City VARCHAR(50) NOT NULL
);
CREATE TABLE Carriers (
    CarrierID INT PRIMARY KEY,
    CarrierName VARCHAR(80) NOT NULL,
    ServiceType VARCHAR(40) NOT NULL
);
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(80) NOT NULL,
    City VARCHAR(50) NOT NULL
);
CREATE TABLE Employees (
    EmployeeID INT PRIMARY KEY,
    EmployeeName VARCHAR(80) NOT NULL,
    SupervisorID INT NULL,
    HubID INT NOT NULL,
    CONSTRAINT FK_Employees_Supervisor FOREIGN KEY (SupervisorID) REFERENCES Employees(EmployeeID),
    CONSTRAINT FK_Employees_Hub FOREIGN KEY (HubID) REFERENCES Hubs(HubID)
);
CREATE TABLE Shipments (
    ShipmentID INT PRIMARY KEY,
    CustomerID INT NOT NULL,
    CarrierID INT NOT NULL,
    OriginHubID INT NOT NULL,
    DestinationHubID INT NOT NULL,
    EmployeeID INT NOT NULL,
    ShipDate DATE NOT NULL,
    ExpectedDate DATE NOT NULL,
    ShippingCost DECIMAL(10,2) NOT NULL CHECK (ShippingCost >= 0),
    ShipmentStatus VARCHAR(20) NOT NULL,
    CONSTRAINT FK_Shipments_Customer FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
    CONSTRAINT FK_Shipments_Carrier FOREIGN KEY (CarrierID) REFERENCES Carriers(CarrierID),
    CONSTRAINT FK_Shipments_Origin FOREIGN KEY (OriginHubID) REFERENCES Hubs(HubID),
    CONSTRAINT FK_Shipments_Destination FOREIGN KEY (DestinationHubID) REFERENCES Hubs(HubID),
    CONSTRAINT FK_Shipments_Employee FOREIGN KEY (EmployeeID) REFERENCES Employees(EmployeeID)
);
CREATE TABLE DeliveryEvents (
    EventID INT PRIMARY KEY,
    ShipmentID INT NOT NULL,
    EventDate DATE NOT NULL,
    EventType VARCHAR(30) NOT NULL,
    EventHubID INT NOT NULL,
    CONSTRAINT FK_Events_Shipment FOREIGN KEY (ShipmentID) REFERENCES Shipments(ShipmentID),
    CONSTRAINT FK_Events_Hub FOREIGN KEY (EventHubID) REFERENCES Hubs(HubID)
);
GO

INSERT INTO Hubs VALUES
(1,'Central Hub','Chennai'),(2,'North Hub','Bengaluru'),(3,'West Hub','Mumbai'),
(4,'South Hub','Coimbatore'),(5,'East Hub','Hyderabad');
INSERT INTO Carriers VALUES
(1,'Swift Express','Air'),(2,'BlueLine Logistics','Road'),(3,'National Parcel','Road'),(4,'SkyShip','Air');
INSERT INTO Customers VALUES
(1,'Aarav Traders','Chennai'),(2,'Meera Stores','Bengaluru'),(3,'Kavin Retail','Mumbai'),
(4,'Nila Textiles','Coimbatore'),(5,'Riya Electronics','Hyderabad'),(6,'Vetri Foods','Chennai');
INSERT INTO Employees VALUES
(1,'Ramesh',NULL,1),(2,'Priya',1,1),(3,'Arun',1,2),(4,'Divya',3,3),(5,'Karthik',3,4);
INSERT INTO Shipments VALUES
(1001,1,1,1,2,2,'2026-11-01','2026-11-03',450,'Delivered'),
(1002,2,2,2,3,3,'2026-11-02','2026-11-04',300,'Delivered'),
(1003,3,1,3,4,4,'2026-11-03','2026-11-05',550,'Delayed'),
(1004,4,3,4,1,5,'2026-11-04','2026-11-06',250,'Delivered'),
(1005,5,2,5,2,3,'2026-11-05','2026-11-07',400,'Delayed'),
(1006,1,4,1,3,2,'2026-11-06','2026-11-08',650,'In Transit'),
(1007,6,3,1,4,2,'2026-11-07','2026-11-09',200,'Delivered'),
(1008,2,1,2,5,3,'2026-11-08','2026-11-10',500,'Delayed'),
(1009,3,2,3,1,4,'2026-11-09','2026-11-11',350,'Delivered');
INSERT INTO DeliveryEvents VALUES
(1,1001,'2026-11-03','Delivered',2),(2,1002,'2026-11-06','Delivered',3),
(3,1003,'2026-11-09','Out for Delivery',4),(4,1004,'2026-11-06','Delivered',1),
(5,1005,'2026-11-11','Delayed',2),(6,1006,'2026-11-08','In Transit',3),
(7,1007,'2026-11-09','Delivered',4),(8,1008,'2026-11-14','Delivered',5),
(9,1009,'2026-11-11','Delivered',1);
GO

-- Ten business questions using INNER, LEFT, FULL and SELF JOINs.

-- 1. Shipments delayed by more than two days, with carrier and hub names.
SELECT s.ShipmentID, c.CarrierName, h.HubName AS OriginHub,
       s.ExpectedDate, MAX(e.EventDate) AS LatestEventDate,
       DATEDIFF(DAY,s.ExpectedDate,MAX(e.EventDate)) AS DelayDays
FROM Shipments s
INNER JOIN Carriers c ON c.CarrierID=s.CarrierID
INNER JOIN Hubs h ON h.HubID=s.OriginHubID
INNER JOIN DeliveryEvents e ON e.ShipmentID=s.ShipmentID
GROUP BY s.ShipmentID,c.CarrierName,h.HubName,s.ExpectedDate
HAVING DATEDIFF(DAY,s.ExpectedDate,MAX(e.EventDate))>2;

-- 2. Hubs with no outbound shipments.
SELECT h.HubID,h.HubName
FROM Hubs h LEFT JOIN Shipments s ON s.OriginHubID=h.HubID
WHERE s.ShipmentID IS NULL;

-- 3. Employees and their supervisors (self join).
SELECT e.EmployeeName AS Employee, sup.EmployeeName AS Supervisor
FROM Employees e LEFT JOIN Employees sup ON sup.EmployeeID=e.SupervisorID;

-- 4. Shipment, customer and carrier details.
SELECT s.ShipmentID,cu.CustomerName,ca.CarrierName,s.ShipmentStatus
FROM Shipments s
INNER JOIN Customers cu ON cu.CustomerID=s.CustomerID
INNER JOIN Carriers ca ON ca.CarrierID=s.CarrierID;

-- 5. All hubs and any shipments originating from them, including empty hubs.
SELECT h.HubName,s.ShipmentID,s.ShipmentStatus
FROM Hubs h LEFT JOIN Shipments s ON s.OriginHubID=h.HubID
ORDER BY h.HubID,s.ShipmentID;

-- 6. All customers and shipments, including customers without shipments.
SELECT cu.CustomerName,s.ShipmentID,s.ShippingCost
FROM Customers cu LEFT JOIN Shipments s ON s.CustomerID=cu.CustomerID;

-- 7. All hubs and all shipment origins, retaining unmatched rows from either side.
SELECT h.HubName,s.ShipmentID,s.OriginHubID
FROM Hubs h FULL OUTER JOIN Shipments s ON s.OriginHubID=h.HubID;

-- 8. Shipment delivery event history.
SELECT s.ShipmentID,e.EventType,e.EventDate,h.HubName
FROM Shipments s INNER JOIN DeliveryEvents e ON e.ShipmentID=s.ShipmentID
INNER JOIN Hubs h ON h.HubID=e.EventHubID
ORDER BY s.ShipmentID,e.EventDate;

-- 9. Customers shipping through more than one carrier.
SELECT cu.CustomerName,COUNT(DISTINCT s.CarrierID) AS CarrierCount
FROM Customers cu INNER JOIN Shipments s ON s.CustomerID=cu.CustomerID
GROUP BY cu.CustomerName HAVING COUNT(DISTINCT s.CarrierID)>1;

-- 10. Shipments whose origin and destination are different hubs.
SELECT s.ShipmentID,oh.HubName AS OriginHub,dh.HubName AS DestinationHub
FROM Shipments s
INNER JOIN Hubs oh ON oh.HubID=s.OriginHubID
INNER JOIN Hubs dh ON dh.HubID=s.DestinationHubID
WHERE s.OriginHubID<>s.DestinationHubID;

-- IN subquery: customers who shipped to every hub.
SELECT cu.CustomerID,cu.CustomerName
FROM Customers cu
WHERE cu.CustomerID IN (
    SELECT s.CustomerID
    FROM Shipments s
    GROUP BY s.CustomerID
    HAVING COUNT(DISTINCT s.DestinationHubID)=(SELECT COUNT(*) FROM Hubs)
);

-- EXISTS subquery: hubs with at least one shipment.
SELECT h.HubID,h.HubName
FROM Hubs h
WHERE EXISTS (SELECT 1 FROM Shipments s WHERE s.OriginHubID=h.HubID);

-- ANY: carriers whose average delay is above at least one carrier average.
WITH CarrierDelay AS (
 SELECT c.CarrierID,c.CarrierName,
        AVG(CAST(DATEDIFF(DAY,s.ExpectedDate,e.EventDate) AS DECIMAL(10,2))) AS AvgDelay
 FROM Carriers c JOIN Shipments s ON s.CarrierID=c.CarrierID
 JOIN DeliveryEvents e ON e.ShipmentID=s.ShipmentID
 GROUP BY c.CarrierID,c.CarrierName
)
SELECT CarrierName,AvgDelay FROM CarrierDelay
WHERE AvgDelay > ANY (SELECT AvgDelay FROM CarrierDelay);

-- ALL: carriers whose average delay exceeds every other carrier's average delay.
WITH CarrierDelay AS (
 SELECT c.CarrierID,c.CarrierName,
        AVG(CAST(DATEDIFF(DAY,s.ExpectedDate,e.EventDate) AS DECIMAL(10,2))) AS AvgDelay
 FROM Carriers c JOIN Shipments s ON s.CarrierID=c.CarrierID
 JOIN DeliveryEvents e ON e.ShipmentID=s.ShipmentID
 GROUP BY c.CarrierID,c.CarrierName
)
SELECT CarrierName,AvgDelay FROM CarrierDelay
WHERE AvgDelay >= ALL (SELECT AvgDelay FROM CarrierDelay);

-- Rewrite 1: correlated EXISTS form.
SELECT h.HubID,h.HubName
FROM Hubs h
WHERE NOT EXISTS (SELECT 1 FROM Shipments s WHERE s.OriginHubID=h.HubID);

-- Equivalent LEFT JOIN form.
SELECT h.HubID,h.HubName
FROM Hubs h LEFT JOIN Shipments s ON s.OriginHubID=h.HubID
WHERE s.ShipmentID IS NULL;

-- Nested subquery: second-highest shipping cost per hub.
SELECT h.HubName,
       (SELECT MAX(x.ShippingCost)
        FROM Shipments x
        WHERE x.OriginHubID=h.HubID
          AND x.ShippingCost < (
              SELECT MAX(y.ShippingCost)
              FROM Shipments y WHERE y.OriginHubID=h.HubID
          )) AS SecondHighestShippingCost
FROM Hubs h
WHERE EXISTS (SELECT 1 FROM Shipments z WHERE z.OriginHubID=h.HubID);
GO
