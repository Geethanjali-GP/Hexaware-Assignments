/*
DAY 7 – SET 2: BANK LOAN PORTFOLIO
SQL Server 2025
*/
IF DB_ID('Day7_BankLoansDB') IS NULL CREATE DATABASE Day7_BankLoansDB;
GO
USE Day7_BankLoansDB;
GO
DROP TABLE IF EXISTS Guarantors;
DROP TABLE IF EXISTS Repayments;
DROP TABLE IF EXISTS Loans;
DROP TABLE IF EXISTS Customers;
DROP TABLE IF EXISTS Branches;
GO

CREATE TABLE Branches(BranchID INT PRIMARY KEY,BranchName VARCHAR(60),Region VARCHAR(40));
CREATE TABLE Customers(CustomerID INT PRIMARY KEY,CustomerName VARCHAR(80),City VARCHAR(50));
CREATE TABLE Loans(LoanID INT PRIMARY KEY,CustomerID INT NOT NULL,BranchID INT NOT NULL,
 LoanAmount DECIMAL(12,2) NOT NULL CHECK(LoanAmount>0),LoanDate DATE NOT NULL,
 DueDate DATE NOT NULL,InstallmentAmount DECIMAL(10,2) NOT NULL,
 InstallmentsDue INT NOT NULL,LoanStatus VARCHAR(20) NOT NULL,
 FOREIGN KEY(CustomerID) REFERENCES Customers(CustomerID),
 FOREIGN KEY(BranchID) REFERENCES Branches(BranchID));
CREATE TABLE Repayments(RepaymentID INT PRIMARY KEY,LoanID INT NOT NULL,PaymentDate DATE NOT NULL,
 Amount DECIMAL(10,2) NOT NULL CHECK(Amount>0),
 FOREIGN KEY(LoanID) REFERENCES Loans(LoanID));
CREATE TABLE Guarantors(LoanID INT NOT NULL,GuarantorCustomerID INT NOT NULL,
 PRIMARY KEY(LoanID,GuarantorCustomerID),
 FOREIGN KEY(LoanID) REFERENCES Loans(LoanID),
 FOREIGN KEY(GuarantorCustomerID) REFERENCES Customers(CustomerID));
GO
INSERT INTO Branches VALUES
(1,'Chennai Main','South'),(2,'Coimbatore Central','South'),(3,'Bengaluru City','South'),
(4,'Mumbai West','West'),(5,'Delhi North','North');
INSERT INTO Customers VALUES
(1,'Ananya Rao','Chennai'),(2,'Bala Kumar','Coimbatore'),(3,'Charan Das','Bengaluru'),
(4,'Divya Shah','Mumbai'),(5,'Eshan Mehta','Delhi'),(6,'Farah Khan','Chennai'),
(7,'Gokul Raj','Coimbatore');
INSERT INTO Loans VALUES
(201,1,1,500000,'2026-01-10','2026-12-01',15000,4,'Active'),
(202,2,2,300000,'2026-02-15','2026-12-10',10000,1,'Active'),
(203,3,3,800000,'2026-03-12','2026-11-01',20000,5,'Overdue'),
(204,1,2,250000,'2026-04-20','2026-12-15',9000,2,'Active'),
(205,4,4,900000,'2026-01-05','2026-10-01',25000,4,'Overdue'),
(206,5,5,400000,'2026-05-08','2026-12-20',12000,0,'Active'),
(207,6,1,150000,'2026-06-18','2026-12-25',5000,1,'Active'),
(208,7,2,600000,'2026-07-01','2026-11-15',18000,3,'Overdue');
INSERT INTO Repayments VALUES
(1,201,'2026-10-01',15000),(2,201,'2026-11-01',15000),
(3,202,'2026-11-10',10000),(4,203,'2026-08-01',20000),
(5,204,'2026-11-15',9000),(6,205,'2026-07-01',25000),
(7,206,'2026-11-20',12000),(8,207,'2026-10-25',5000);
INSERT INTO Guarantors VALUES
(201,2),(202,1),(203,4),(204,3),(205,1),(206,7),(207,5),(208,6);
GO

-- Ten business questions using joins and self joins.

-- 1. Loans overdue by more than three instalments.
SELECT l.LoanID,c.CustomerName,b.BranchName,l.InstallmentsDue,l.LoanAmount
FROM Loans l INNER JOIN Customers c ON c.CustomerID=l.CustomerID
INNER JOIN Branches b ON b.BranchID=l.BranchID
WHERE l.InstallmentsDue>3;

-- 2. Customers with loans in more than one branch.
SELECT c.CustomerID,c.CustomerName,COUNT(DISTINCT l.BranchID) AS BranchCount
FROM Customers c INNER JOIN Loans l ON l.CustomerID=c.CustomerID
GROUP BY c.CustomerID,c.CustomerName HAVING COUNT(DISTINCT l.BranchID)>1;

-- 3. Guarantors who are also borrowers (self relationship through Customers).
SELECT DISTINCT g.CustomerID AS GuarantorCustomerID,g.CustomerName AS GuarantorName,
       borrower.CustomerID AS BorrowerCustomerID,borrower.CustomerName AS BorrowerName
FROM Guarantors gu
INNER JOIN Customers g ON g.CustomerID=gu.GuarantorCustomerID
INNER JOIN Loans l ON l.LoanID=gu.LoanID
INNER JOIN Customers borrower ON borrower.CustomerID=l.CustomerID
WHERE EXISTS(SELECT 1 FROM Loans ownLoan WHERE ownLoan.CustomerID=g.CustomerID);

-- 4. Branches with no loans.
SELECT b.BranchID,b.BranchName
FROM Branches b LEFT JOIN Loans l ON l.BranchID=b.BranchID
WHERE l.LoanID IS NULL;

-- 5. Loan, borrower and branch details.
SELECT l.LoanID,c.CustomerName,b.BranchName,l.LoanAmount,l.LoanStatus
FROM Loans l INNER JOIN Customers c ON c.CustomerID=l.CustomerID
INNER JOIN Branches b ON b.BranchID=l.BranchID;

-- 6. All branches and their loan totals, including branches with no loans.
SELECT b.BranchName,COUNT(l.LoanID) AS LoanCount,COALESCE(SUM(l.LoanAmount),0) AS TotalLoanAmount
FROM Branches b LEFT JOIN Loans l ON l.BranchID=b.BranchID
GROUP BY b.BranchName;

-- 7. Repayment history with borrower names.
SELECT r.RepaymentID,l.LoanID,c.CustomerName,r.PaymentDate,r.Amount
FROM Repayments r INNER JOIN Loans l ON l.LoanID=r.LoanID
INNER JOIN Customers c ON c.CustomerID=l.CustomerID;

-- 8. Borrowers and guarantors.
SELECT l.LoanID,b.CustomerName AS Borrower,g.CustomerName AS Guarantor
FROM Loans l INNER JOIN Customers b ON b.CustomerID=l.CustomerID
INNER JOIN Guarantors gu ON gu.LoanID=l.LoanID
INNER JOIN Customers g ON g.CustomerID=gu.GuarantorCustomerID;

-- 9. Loans with no repayment record.
SELECT l.LoanID,l.CustomerID,l.LoanAmount
FROM Loans l LEFT JOIN Repayments r ON r.LoanID=l.LoanID
WHERE r.RepaymentID IS NULL;

-- 10. Branch-wise customer loan exposure.
SELECT b.BranchName,COUNT(DISTINCT l.CustomerID) AS BorrowerCount,
 SUM(l.LoanAmount) AS TotalExposure
FROM Branches b INNER JOIN Loans l ON l.BranchID=b.BranchID
GROUP BY b.BranchName;

-- Correlated subquery: customer exposure greater than that customer's branch average loan.
SELECT c.CustomerID,c.CustomerName
FROM Customers c
WHERE (SELECT COALESCE(SUM(l.LoanAmount),0) FROM Loans l WHERE l.CustomerID=c.CustomerID)
>
(SELECT AVG(x.BranchExposure) FROM
 (SELECT SUM(l2.LoanAmount) AS BranchExposure FROM Loans l2 GROUP BY l2.BranchID) x);

-- Uncorrelated subquery: total exposure greater than average branch exposure.
SELECT c.CustomerID,c.CustomerName
FROM Customers c
WHERE (SELECT COALESCE(SUM(l.LoanAmount),0) FROM Loans l WHERE l.CustomerID=c.CustomerID)
>
(SELECT AVG(BranchExposure) FROM
 (SELECT SUM(LoanAmount) AS BranchExposure FROM Loans GROUP BY BranchID) a);

-- EXISTS: customers with a loan but no repayment in the last 60 days.
SELECT c.CustomerID,c.CustomerName
FROM Customers c
WHERE EXISTS(SELECT 1 FROM Loans l WHERE l.CustomerID=c.CustomerID)
AND NOT EXISTS(
 SELECT 1 FROM Loans l JOIN Repayments r ON r.LoanID=l.LoanID
 WHERE l.CustomerID=c.CustomerID AND r.PaymentDate>=DATEADD(DAY,-60,CAST(GETDATE() AS date))
);

-- Nested subquery: branches whose highest loan exceeds the bank-wide average of branch maxima.
SELECT b.BranchID,b.BranchName
FROM Branches b
WHERE (SELECT MAX(l.LoanAmount) FROM Loans l WHERE l.BranchID=b.BranchID)
>
(SELECT AVG(BranchMaximum) FROM
 (SELECT MAX(LoanAmount) AS BranchMaximum FROM Loans GROUP BY BranchID) x);
GO
