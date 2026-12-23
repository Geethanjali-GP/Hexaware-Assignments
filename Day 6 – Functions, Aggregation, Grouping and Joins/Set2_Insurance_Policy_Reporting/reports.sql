/*
DAY 6 – SET 2: INSURANCE POLICY REPORTING
Assumed tables:
Customers(CustomerID, CustomerName, DateOfBirth)
Products(ProductID, ProductName)
Agents(AgentID, AgentName)
Policies(PolicyID, PolicyNumber, CustomerID, ProductID, AgentID, StartDate, EndDate, PremiumAmount, PolicyStatus)
Claims(ClaimID, PolicyID, ClaimDate, ClaimAmount, SettlementAmount, ClaimStatus, DamageCategory)
*/
-- 1. Active policies expiring in the next 30 days
SELECT PolicyID,PolicyNumber,EndDate,PolicyStatus
FROM Policies
WHERE PolicyStatus='Active'
 AND EndDate>=CAST(GETDATE() AS date)
 AND EndDate<DATEADD(DAY,30,CAST(GETDATE() AS date))
ORDER BY EndDate;

-- 2. Premium collected per product
SELECT pr.ProductID,pr.ProductName,ROUND(SUM(p.PremiumAmount),2) AS PremiumCollected
FROM Policies p JOIN Products pr ON pr.ProductID=p.ProductID
WHERE p.PolicyStatus='Active'
GROUP BY pr.ProductID,pr.ProductName
ORDER BY PremiumCollected DESC;

-- 3. Customers with more than one active policy
SELECT c.CustomerID,c.CustomerName,COUNT(*) AS ActivePolicyCount
FROM Customers c JOIN Policies p ON p.CustomerID=c.CustomerID
WHERE p.PolicyStatus='Active'
GROUP BY c.CustomerID,c.CustomerName
HAVING COUNT(*)>1;

-- 4. Claim ratio per product
SELECT pr.ProductID,pr.ProductName,
 SUM(COALESCE(cl.ClaimAmount,0)) AS TotalClaims,
 SUM(p.PremiumAmount) AS TotalPremium,
 ROUND(100.0*SUM(COALESCE(cl.ClaimAmount,0))/NULLIF(SUM(p.PremiumAmount),0),2) AS ClaimRatioPercent
FROM Products pr JOIN Policies p ON p.ProductID=pr.ProductID
LEFT JOIN Claims cl ON cl.PolicyID=p.PolicyID
GROUP BY pr.ProductID,pr.ProductName;

-- 5. Policies without claims
SELECT p.PolicyID,p.PolicyNumber,p.CustomerID,p.ProductID
FROM Policies p LEFT JOIN Claims cl ON cl.PolicyID=p.PolicyID
WHERE cl.ClaimID IS NULL;

-- 6. Average premium by customer age band
WITH A AS (
 SELECT p.PremiumAmount,
 DATEDIFF(YEAR,c.DateOfBirth,GETDATE())-
 CASE WHEN DATEADD(YEAR,DATEDIFF(YEAR,c.DateOfBirth,GETDATE()),c.DateOfBirth)>GETDATE()
 THEN 1 ELSE 0 END AS Age
 FROM Policies p JOIN Customers c ON c.CustomerID=p.CustomerID
)
SELECT CASE WHEN Age<25 THEN 'Under 25'
 WHEN Age BETWEEN 25 AND 39 THEN '25-39'
 WHEN Age BETWEEN 40 AND 59 THEN '40-59' ELSE '60+' END AS AgeBand,
 ROUND(AVG(PremiumAmount),2) AS AveragePremium
FROM A
GROUP BY CASE WHEN Age<25 THEN 'Under 25'
 WHEN Age BETWEEN 25 AND 39 THEN '25-39'
 WHEN Age BETWEEN 40 AND 59 THEN '40-59' ELSE '60+' END;

-- 7. Monthly new policies
SELECT FORMAT(StartDate,'yyyy-MM') AS PolicyMonth,COUNT(*) AS NewPolicyCount
FROM Policies GROUP BY FORMAT(StartDate,'yyyy-MM') ORDER BY PolicyMonth;

-- 8. Top five agents by premium
SELECT TOP 5 a.AgentID,a.AgentName,ROUND(SUM(p.PremiumAmount),2) AS TotalPremium
FROM Policies p JOIN Agents a ON a.AgentID=p.AgentID
GROUP BY a.AgentID,a.AgentName ORDER BY TotalPremium DESC;

-- Policy age band and masked policy number
SELECT CONCAT('****',RIGHT(PolicyNumber,4)) AS MaskedPolicyNumber,
 DATEDIFF(YEAR,StartDate,GETDATE()) AS ApproxPolicyAgeYears,
 CASE WHEN DATEDIFF(DAY,StartDate,GETDATE())<365 THEN 'Less than 1 year'
 WHEN DATEDIFF(YEAR,StartDate,GETDATE()) BETWEEN 1 AND 4 THEN '1-4 years'
 WHEN DATEDIFF(YEAR,StartDate,GETDATE()) BETWEEN 5 AND 9 THEN '5-9 years'
 ELSE '10+ years' END AS PolicyAgeBand,
 DATEADD(DAY,30,EndDate) AS DateThirtyDaysAfterExpiry,
 UPPER(pr.ProductName) AS ProductDisplayName
FROM Policies p JOIN Products pr ON pr.ProductID=p.ProductID;

-- WHERE filters rows before grouping; HAVING filters grouped results.
SELECT CustomerID,COUNT(*) AS ActivePolicyCount
FROM Policies WHERE PolicyStatus='Active'
GROUP BY CustomerID HAVING COUNT(*)>1;
