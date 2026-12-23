/*
DAY 6 – SET 3: TELECOM USAGE AND BILLING REPORTING
Assumed tables:
Subscribers(SubscriberID, SubscriberName, PlanID, CircleID, DataLimitGB)
Plans(PlanID, PlanName, MonthlyFee, IncludedDataGB)
CallRecords(CallID, SubscriberID, CallDate, CallDurationMinutes)
UsageRecords(UsageID, SubscriberID, UsageDate, DataUsedGB, SessionMinutes)
Invoices(InvoiceID, SubscriberID, InvoiceNumber, InvoiceDate, DueDate, InvoiceAmount, PaidAmount, InvoiceStatus)
*/
-- 1. Total call minutes per plan
SELECT p.PlanID,p.PlanName,SUM(c.CallDurationMinutes) AS TotalCallMinutes
FROM Plans p JOIN Subscribers s ON s.PlanID=p.PlanID
JOIN CallRecords c ON c.SubscriberID=s.SubscriberID
GROUP BY p.PlanID,p.PlanName ORDER BY TotalCallMinutes DESC;

-- 2. Subscribers exceeding data limit
SELECT s.SubscriberID,s.SubscriberName,p.PlanName,s.DataLimitGB,
 SUM(u.DataUsedGB) AS TotalDataUsedGB
FROM Subscribers s JOIN Plans p ON p.PlanID=s.PlanID
JOIN UsageRecords u ON u.SubscriberID=s.SubscriberID
GROUP BY s.SubscriberID,s.SubscriberName,p.PlanName,s.DataLimitGB
HAVING SUM(u.DataUsedGB)>s.DataLimitGB;

-- 3. Month-wise revenue
SELECT FORMAT(InvoiceDate,'yyyy-MM') AS RevenueMonth,
 ROUND(SUM(InvoiceAmount),2) AS MonthlyRevenue
FROM Invoices GROUP BY FORMAT(InvoiceDate,'yyyy-MM') ORDER BY RevenueMonth;

-- 4. Invoices overdue by more than 15 days
SELECT InvoiceID,InvoiceNumber,SubscriberID,DueDate,
 DATEDIFF(DAY,DueDate,CAST(GETDATE() AS date)) AS DaysOverdue,
 InvoiceAmount-COALESCE(PaidAmount,0) AS OutstandingAmount
FROM Invoices
WHERE DueDate<DATEADD(DAY,-15,CAST(GETDATE() AS date))
 AND InvoiceStatus<>'Paid' ORDER BY DaysOverdue DESC;

-- 5. Subscribers with no usage
SELECT s.SubscriberID,s.SubscriberName
FROM Subscribers s LEFT JOIN UsageRecords u ON u.SubscriberID=s.SubscriberID
WHERE u.UsageID IS NULL;

-- 6. ARPU by circle
SELECT s.CircleID,
 ROUND(SUM(i.InvoiceAmount)/NULLIF(COUNT(DISTINCT s.SubscriberID),0),2) AS ARPU
FROM Subscribers s JOIN Invoices i ON i.SubscriberID=s.SubscriberID
GROUP BY s.CircleID ORDER BY ARPU DESC;

-- 7. Plan popularity
SELECT p.PlanID,p.PlanName,COUNT(s.SubscriberID) AS SubscriberCount
FROM Plans p LEFT JOIN Subscribers s ON s.PlanID=p.PlanID
GROUP BY p.PlanID,p.PlanName ORDER BY SubscriberCount DESC;

-- 8. Top ten data consumers
SELECT TOP 10 s.SubscriberID,s.SubscriberName,
 ROUND(SUM(u.DataUsedGB),2) AS TotalDataUsedGB
FROM Subscribers s JOIN UsageRecords u ON u.SubscriberID=s.SubscriberID
GROUP BY s.SubscriberID,s.SubscriberName ORDER BY TotalDataUsedGB DESC;

-- Formatted invoice number and due-date status
SELECT UPPER(CONCAT('INV-',RIGHT(CONCAT('000000',CAST(i.InvoiceID AS varchar(6))),6))) AS FormattedInvoiceNumber,
 CONCAT(LEFT(s.SubscriberName,1),'***') AS MaskedSubscriberName,
 FORMAT(i.InvoiceDate,'dd-MMM-yyyy') AS InvoiceDateDisplay,
 FORMAT(i.DueDate,'dd-MMM-yyyy') AS DueDateDisplay,
 DATEDIFF(DAY,CAST(GETDATE() AS date),i.DueDate) AS DaysUntilDue,
 CASE WHEN i.InvoiceStatus='Paid' THEN 'Paid'
 WHEN i.DueDate<CAST(GETDATE() AS date) THEN 'Overdue'
 WHEN i.DueDate=CAST(GETDATE() AS date) THEN 'Due today'
 ELSE 'Not yet due' END AS DueDateStatus
FROM Invoices i JOIN Subscribers s ON s.SubscriberID=i.SubscriberID;

-- NULL behaviour for subscribers with missing usage rows
SELECT COUNT(*) AS SubscriberRows,COUNT(u.DataUsedGB) AS SubscribersWithUsageValue,
 SUM(u.DataUsedGB) AS TotalDataUsedGB,AVG(u.DataUsedGB) AS AverageDataUsedGB
FROM Subscribers s LEFT JOIN UsageRecords u ON u.SubscriberID=s.SubscriberID;
-- COUNT(*) counts joined rows; COUNT(column), SUM and AVG ignore NULL values.
