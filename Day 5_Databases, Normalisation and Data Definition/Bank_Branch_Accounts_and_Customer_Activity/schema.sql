-- Day 5 Set 2: Bank Branch Accounts and Customer Activity
-- Run in SQL Server Management Studio (SSMS).

IF DB_ID('BankBranchDB') IS NULL
    CREATE DATABASE BankBranchDB;
GO
USE BankBranchDB;
GO

-- Drop child tables first so the script can be rerun.
DROP TABLE IF EXISTS dbo.Transactions;
DROP TABLE IF EXISTS dbo.CustomerAccounts;
DROP TABLE IF EXISTS dbo.Accounts;
DROP TABLE IF EXISTS dbo.Customers;
DROP TABLE IF EXISTS dbo.RelationshipManagers;
DROP TABLE IF EXISTS dbo.Branches;
GO

CREATE TABLE dbo.Branches (
    BranchID INT IDENTITY(1,1) PRIMARY KEY,
    BranchCode VARCHAR(10) NOT NULL UNIQUE,
    BranchName VARCHAR(100) NOT NULL,
    Address VARCHAR(200) NOT NULL
);

CREATE TABLE dbo.RelationshipManagers (
    ManagerID INT IDENTITY(1,1) PRIMARY KEY,
    ManagerCode VARCHAR(15) NOT NULL UNIQUE,
    ManagerName VARCHAR(100) NOT NULL,
    Phone VARCHAR(20) NOT NULL UNIQUE,
    BranchID INT NOT NULL,
    CONSTRAINT FK_Manager_Branch FOREIGN KEY (BranchID)
        REFERENCES dbo.Branches(BranchID)
        ON UPDATE CASCADE ON DELETE NO ACTION
);

CREATE TABLE dbo.Customers (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerCode VARCHAR(15) NOT NULL UNIQUE,
    CustomerName VARCHAR(100) NOT NULL,
    Email VARCHAR(120) NOT NULL UNIQUE,
    Phone VARCHAR(20) NOT NULL UNIQUE,
    Address VARCHAR(250) NOT NULL
);

CREATE TABLE dbo.Accounts (
    AccountID INT IDENTITY(1,1) PRIMARY KEY,
    AccountNumber VARCHAR(20) NOT NULL UNIQUE,
    AccountType VARCHAR(20) NOT NULL
        CHECK (AccountType IN ('Savings', 'Current', 'Fixed Deposit')),
    BranchID INT NOT NULL,
    ManagerID INT NOT NULL,
    Balance DECIMAL(14,2) NOT NULL
        CHECK (Balance >= 0),
    OpenedDate DATE NOT NULL
        CONSTRAINT DF_Accounts_OpenedDate DEFAULT (CONVERT(date, GETDATE())),
    AccountStatus VARCHAR(15) NOT NULL
        CONSTRAINT DF_Accounts_Status DEFAULT ('Active')
        CHECK (AccountStatus IN ('Active', 'Inactive', 'Closed')),
    CONSTRAINT FK_Account_Branch FOREIGN KEY (BranchID)
        REFERENCES dbo.Branches(BranchID)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT FK_Account_Manager FOREIGN KEY (ManagerID)
        REFERENCES dbo.RelationshipManagers(ManagerID)
        ON UPDATE CASCADE ON DELETE NO ACTION
);

-- Link table supports single-holder and joint accounts.
-- Composite primary key prevents the same customer being linked twice to one account.
CREATE TABLE dbo.CustomerAccounts (
    CustomerID INT NOT NULL,
    AccountID INT NOT NULL,
    HolderRole VARCHAR(20) NOT NULL DEFAULT ('Primary')
        CHECK (HolderRole IN ('Primary', 'Joint')),
    CONSTRAINT PK_CustomerAccounts PRIMARY KEY (CustomerID, AccountID),
    CONSTRAINT FK_CustomerAccounts_Customer FOREIGN KEY (CustomerID)
        REFERENCES dbo.Customers(CustomerID)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT FK_CustomerAccounts_Account FOREIGN KEY (AccountID)
        REFERENCES dbo.Accounts(AccountID)
        ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE dbo.Transactions (
    TransactionID INT IDENTITY(1,1) PRIMARY KEY,
    AccountID INT NOT NULL,
    TransactionDate DATETIME2 NOT NULL DEFAULT (SYSDATETIME()),
    TransactionType VARCHAR(20) NOT NULL
        CHECK (TransactionType IN ('Deposit', 'Withdrawal', 'Transfer')),
    Amount DECIMAL(14,2) NOT NULL CHECK (Amount > 0),
    Description VARCHAR(200) NULL,
    CONSTRAINT FK_Transactions_Account FOREIGN KEY (AccountID)
        REFERENCES dbo.Accounts(AccountID)
        ON UPDATE CASCADE ON DELETE CASCADE
);
GO
