-- Day 5 Set 1: Retail Inventory and Product Reviews
-- SQL Server schema (run this file in SSMS)

IF DB_ID('RetailInventoryDB') IS NULL
    CREATE DATABASE RetailInventoryDB;
GO

USE RetailInventoryDB;
GO

-- Drop child tables first so the script can be rerun.
DROP TABLE IF EXISTS dbo.Inventory;
DROP TABLE IF EXISTS dbo.Product;
DROP TABLE IF EXISTS dbo.Warehouse;
DROP TABLE IF EXISTS dbo.Supplier;
DROP TABLE IF EXISTS dbo.Category;
GO

CREATE TABLE dbo.Category (
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE dbo.Supplier (
    SupplierID INT IDENTITY(1,1) PRIMARY KEY,
    SupplierName VARCHAR(100) NOT NULL,
    Phone VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE dbo.Warehouse (
    WarehouseID INT IDENTITY(1,1) PRIMARY KEY,
    WarehouseName VARCHAR(100) NOT NULL UNIQUE,
    Location VARCHAR(120) NOT NULL
);

CREATE TABLE dbo.Product (
    ProductID INT IDENTITY(1,1) PRIMARY KEY,
    SKU VARCHAR(30) NOT NULL UNIQUE,
    ProductName VARCHAR(120) NOT NULL,
    CategoryID INT NOT NULL,
    SupplierID INT NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL CHECK (UnitPrice >= 0),
    IsDiscontinued BIT NOT NULL CONSTRAINT DF_Product_IsDiscontinued DEFAULT (0),
    CONSTRAINT FK_Product_Category FOREIGN KEY (CategoryID)
        REFERENCES dbo.Category(CategoryID)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT FK_Product_Supplier FOREIGN KEY (SupplierID)
        REFERENCES dbo.Supplier(SupplierID)
        ON UPDATE CASCADE ON DELETE NO ACTION
);

CREATE TABLE dbo.Inventory (
    ProductID INT NOT NULL,
    WarehouseID INT NOT NULL,
    Quantity INT NOT NULL CONSTRAINT DF_Inventory_Quantity DEFAULT (0)
        CHECK (Quantity >= 0),
    LastUpdated DATETIME2 NOT NULL CONSTRAINT DF_Inventory_LastUpdated DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Inventory PRIMARY KEY (ProductID, WarehouseID),
    CONSTRAINT FK_Inventory_Product FOREIGN KEY (ProductID)
        REFERENCES dbo.Product(ProductID)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT FK_Inventory_Warehouse FOREIGN KEY (WarehouseID)
        REFERENCES dbo.Warehouse(WarehouseID)
        ON UPDATE CASCADE ON DELETE NO ACTION
);
GO
