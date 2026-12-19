-- Day 5 Set 1: sample data and required demonstrations
USE RetailInventoryDB;
GO

INSERT INTO dbo.Category (CategoryName) VALUES
('Electronics'), ('Home Appliances'), ('Stationery'), ('Furniture'), ('Clothing'),
('Footwear'), ('Kitchen'), ('Sports'), ('Beauty'), ('Toys');

INSERT INTO dbo.Supplier (SupplierName, Phone) VALUES
('Alpha Traders', '9000000001'), ('Bright Supplies', '9000000002'),
('City Distributors', '9000000003'), ('Delta Wholesale', '9000000004'),
('Evergreen Stores', '9000000005'), ('First Choice', '9000000006'),
('Global Products', '9000000007'), ('Horizon Suppliers', '9000000008'),
('India Merchants', '9000000009'), ('Jupiter Retail', '9000000010');

INSERT INTO dbo.Warehouse (WarehouseName, Location) VALUES
('Central Warehouse', 'Coimbatore'), ('North Warehouse', 'Chennai'),
('South Warehouse', 'Madurai'), ('East Warehouse', 'Salem'),
('West Warehouse', 'Erode'), ('City Warehouse', 'Tiruppur'),
('Main Depot', 'Bengaluru'), ('Reserve Depot', 'Mysuru'),
('Retail Hub', 'Trichy'), ('Distribution Hub', 'Pondicherry');

INSERT INTO dbo.Product (SKU, ProductName, CategoryID, SupplierID, UnitPrice, IsDiscontinued) VALUES
('SKU001', 'Wireless Mouse', 1, 1, 499.00, 0),
('SKU002', 'Bluetooth Speaker', 1, 2, 1299.00, 0),
('SKU003', 'Electric Kettle', 2, 3, 899.00, 0),
('SKU004', 'Notebook Pack', 3, 4, 120.00, 0),
('SKU005', 'Office Chair', 4, 5, 3499.00, 0),
('SKU006', 'Cotton T-Shirt', 5, 6, 599.00, 0),
('SKU007', 'Running Shoes', 6, 7, 2199.00, 0),
('SKU008', 'Cookware Set', 7, 8, 1799.00, 0),
('SKU009', 'Yoga Mat', 8, 9, 699.00, 1),
('SKU010', 'Building Blocks', 10, 10, 399.00, 1);

INSERT INTO dbo.Inventory (ProductID, WarehouseID, Quantity) VALUES
(1,1,50),(2,1,30),(3,2,25),(4,2,100),(5,3,12),
(6,4,40),(7,5,18),(8,6,22),(9,7,10),(10,8,15);

-- Four intentionally failing inserts. TRY/CATCH lets the remaining script continue.
BEGIN TRY
    INSERT INTO dbo.Product (SKU, ProductName, CategoryID, SupplierID, UnitPrice)
    VALUES ('SKU001', 'Duplicate SKU Item', 1, 1, 100.00);
END TRY
BEGIN CATCH
    PRINT 'Expected failure 1 - duplicate SKU: ' + ERROR_MESSAGE();
END CATCH;

BEGIN TRY
    INSERT INTO dbo.Product (SKU, ProductName, CategoryID, SupplierID, UnitPrice)
    VALUES ('SKU011', 'Invalid Category Item', 999, 1, 100.00);
END TRY
BEGIN CATCH
    PRINT 'Expected failure 2 - invalid CategoryID: ' + ERROR_MESSAGE();
END CATCH;

BEGIN TRY
    INSERT INTO dbo.Inventory (ProductID, WarehouseID, Quantity)
    VALUES (1, 9, -5);
END TRY
BEGIN CATCH
    PRINT 'Expected failure 3 - negative quantity: ' + ERROR_MESSAGE();
END CATCH;

BEGIN TRY
    INSERT INTO dbo.Product (SKU, ProductName, CategoryID, SupplierID, UnitPrice)
    VALUES ('SKU012', NULL, 1, 1, 100.00);
END TRY
BEGIN CATCH
    PRINT 'Expected failure 4 - NULL product name: ' + ERROR_MESSAGE();
END CATCH;

-- Updating supplier phone number: show before and after.
SELECT SupplierID, SupplierName, Phone
FROM dbo.Supplier
WHERE SupplierID = 1;

UPDATE dbo.Supplier
SET Phone = '9111111111'
WHERE SupplierID = 1;

SELECT SupplierID, SupplierName, Phone
FROM dbo.Supplier
WHERE SupplierID = 1;

-- Deleting discontinued SKUs: show before and after.
SELECT ProductID, SKU, ProductName, IsDiscontinued
FROM dbo.Product
WHERE IsDiscontinued = 1;

DELETE FROM dbo.Product
WHERE IsDiscontinued = 1;

SELECT ProductID, SKU, ProductName, IsDiscontinued
FROM dbo.Product
WHERE IsDiscontinued = 1;

-- Confirming that each main table has at least 10 inserted rows before discontinued deletion.
SELECT 'Category' AS TableName, COUNT(*) AS TotalRows FROM dbo.Category
UNION ALL SELECT 'Supplier', COUNT(*) FROM dbo.Supplier
UNION ALL SELECT 'Warehouse', COUNT(*) FROM dbo.Warehouse
UNION ALL SELECT 'Product (after discontinued deletion)', COUNT(*) FROM dbo.Product
UNION ALL SELECT 'Inventory', COUNT(*) FROM dbo.Inventory;
GO
