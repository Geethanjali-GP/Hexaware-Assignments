-- Day 5 Set 2: sample data, CRUD, filters and DROP/TRUNCATE/DELETE demonstration
USE BankBranchDB;
GO

INSERT INTO dbo.Branches (BranchCode, BranchName, Address) VALUES
('BR001','Gandhipuram Branch','Gandhipuram, Coimbatore'),
('BR002','RS Puram Branch','RS Puram, Coimbatore'),
('BR003','Peelamedu Branch','Peelamedu, Coimbatore');

INSERT INTO dbo.RelationshipManagers (ManagerCode, ManagerName, Phone, BranchID) VALUES
('RM001','Anand Kumar','9000000101',1),
('RM002','Banu Priya','9000000102',1),
('RM003','Charan Raj','9000000103',2),
('RM004','Deepa S','9000000104',2),
('RM005','Ezhil V','9000000105',3);

INSERT INTO dbo.Customers (CustomerCode, CustomerName, Email, Phone, Address) VALUES
('C001','Arun Kumar','arun@example.com','9100000001','Coimbatore'),
('C002','Bala Devi','bala@example.com','9100000002','Coimbatore'),
('C003','Charu M','charu@example.com','9100000003','Tiruppur'),
('C004','Dinesh R','dinesh@example.com','9100000004','Erode'),
('C005','Esha P','esha@example.com','9100000005','Salem'),
('C006','Farhan A','farhan@example.com','9100000006','Coimbatore'),
('C007','Gita S','gita@example.com','9100000007','Pollachi'),
('C008','Hari K','hari@example.com','9100000008','Coimbatore');

INSERT INTO dbo.Accounts
(AccountNumber, AccountType, BranchID, ManagerID, Balance, OpenedDate, AccountStatus) VALUES
('100000000001','Savings',1,1,25000.00,'2026-10-05','Active'),
('100000000002','Current',1,2,85000.00,'2026-11-12','Active'),
('100000000003','Savings',2,3,18000.00,'2026-09-20','Active'),
('100000000004','Savings',2,4,42000.00,'2026-12-01','Active'),
('100000000005','Fixed Deposit',3,5,150000.00,'2026-10-22','Active'),
('100000000006','Savings',1,1,9500.00,'2026-08-15','Active'),
('100000000007','Current',2,3,67000.00,'2026-11-28','Active'),
('100000000008','Savings',3,5,32000.00,'2026-12-10','Active');

INSERT INTO dbo.CustomerAccounts (CustomerID, AccountID, HolderRole) VALUES
(1,1,'Primary'),(2,2,'Primary'),(3,3,'Primary'),(4,4,'Primary'),
(5,5,'Primary'),(6,6,'Primary'),(7,7,'Primary'),(8,8,'Primary'),
(1,3,'Joint');

INSERT INTO dbo.Transactions (AccountID, TransactionDate, TransactionType, Amount, Description) VALUES
(1,'2026-12-01T09:10:00','Deposit',5000,'Cash deposit'),
(1,'2026-12-05T11:20:00','Withdrawal',1000,'ATM withdrawal'),
(2,'2026-11-15T10:00:00','Deposit',15000,'Salary credit'),
(3,'2026-10-01T14:30:00','Transfer',2500,'Fund transfer'),
(4,'2026-12-03T16:45:00','Deposit',7000,'Cash deposit'),
(5,'2026-10-25T12:00:00','Deposit',50000,'Fixed deposit opened'),
(6,'2026-08-20T09:00:00','Withdrawal',500,'ATM withdrawal'),
(7,'2026-11-30T17:10:00','Deposit',9000,'Business receipt');

-- INSERT example: add a customer and an account, then link the customer.
INSERT INTO dbo.Customers (CustomerCode, CustomerName, Email, Phone, Address)
VALUES ('C009','Ira N','ira@example.com','9100000009','Coimbatore');

INSERT INTO dbo.Accounts
(AccountNumber, AccountType, BranchID, ManagerID, Balance, OpenedDate)
VALUES ('100000000009','Savings',1,1,12000.00,'2026-12-15');

INSERT INTO dbo.CustomerAccounts (CustomerID, AccountID, HolderRole)
VALUES (9,9,'Primary');

-- UPDATE example.
UPDATE dbo.Accounts
SET Balance = Balance + 1500
WHERE AccountNumber = '100000000001';

-- DELETE example: delete only a test transaction.
INSERT INTO dbo.Transactions (AccountID, TransactionType, Amount, Description)
VALUES (9,'Deposit',100,'Temporary test transaction');

DELETE FROM dbo.Transactions
WHERE Description = 'Temporary test transaction';

-- WHERE clause examples using AND, OR, IN and BETWEEN.
-- Last quarter relative to the current date, and balance above a chosen threshold.
DECLARE @QuarterStart DATE =
    DATEADD(QUARTER, DATEDIFF(QUARTER, 0, GETDATE()) - 1, 0);
DECLARE @QuarterEnd DATE =
    DATEADD(QUARTER, DATEDIFF(QUARTER, 0, GETDATE()), 0);
DECLARE @BalanceThreshold DECIMAL(14,2) = 20000;

-- BETWEEN: accounts opened in the last quarter with balance above threshold.
SELECT AccountNumber, AccountType, Balance, OpenedDate
FROM dbo.Accounts
WHERE OpenedDate BETWEEN @QuarterStart AND DATEADD(DAY, -1, @QuarterEnd)
  AND Balance > @BalanceThreshold;

-- AND + IN: active Savings or Current accounts above threshold.
SELECT AccountNumber, AccountType, Balance
FROM dbo.Accounts
WHERE AccountStatus = 'Active'
  AND AccountType IN ('Savings', 'Current')
  AND Balance > @BalanceThreshold;

-- OR: accounts opened in the last quarter OR accounts with a high balance.
SELECT AccountNumber, Balance, OpenedDate
FROM dbo.Accounts
WHERE (OpenedDate >= @QuarterStart AND OpenedDate < @QuarterEnd)
   OR Balance >= 100000;

-- DROP, TRUNCATE and DELETE comparison on separate test tables.
-- Each test table has an IDENTITY column to demonstrate identity behaviour.
DROP TABLE IF EXISTS dbo.Test_Delete;
DROP TABLE IF EXISTS dbo.Test_Truncate;
DROP TABLE IF EXISTS dbo.Test_Drop;
GO

CREATE TABLE dbo.Test_Delete (
    ID INT IDENTITY(1,1) PRIMARY KEY,
    TestValue VARCHAR(30)
);
CREATE TABLE dbo.Test_Truncate (
    ID INT IDENTITY(1,1) PRIMARY KEY,
    TestValue VARCHAR(30)
);
CREATE TABLE dbo.Test_Drop (
    ID INT IDENTITY(1,1) PRIMARY KEY,
    TestValue VARCHAR(30)
);

INSERT INTO dbo.Test_Delete (TestValue) VALUES ('A'),('B'),('C');
INSERT INTO dbo.Test_Truncate (TestValue) VALUES ('A'),('B'),('C');
INSERT INTO dbo.Test_Drop (TestValue) VALUES ('A'),('B'),('C');

-- Record initial rows and identity values.
SELECT * FROM dbo.Test_Delete;
SELECT * FROM dbo.Test_Truncate;
SELECT * FROM dbo.Test_Drop;

-- DELETE removes rows; table remains. Identity is not reset.
DELETE FROM dbo.Test_Delete;
INSERT INTO dbo.Test_Delete (TestValue) VALUES ('After DELETE');
SELECT * FROM dbo.Test_Delete; -- next ID continues (4)

-- TRUNCATE removes all rows; table remains and identity resets.
TRUNCATE TABLE dbo.Test_Truncate;
INSERT INTO dbo.Test_Truncate (TestValue) VALUES ('After TRUNCATE');
SELECT * FROM dbo.Test_Truncate; -- ID restarts at 1

-- DROP removes the table definition and its data.
DROP TABLE dbo.Test_Drop;
SELECT 'Test_Drop table was dropped.' AS Result;

-- Rollback demonstration: DELETE can be rolled back inside a transaction.
BEGIN TRANSACTION;
DELETE FROM dbo.Test_Delete;
SELECT * FROM dbo.Test_Delete;
ROLLBACK TRANSACTION;
SELECT * FROM dbo.Test_Delete; -- row is restored after rollback
GO
