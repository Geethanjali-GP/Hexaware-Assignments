# Retail Inventory – ER Diagram

```mermaid
erDiagram
    CATEGORY ||--o{ PRODUCT : contains
    SUPPLIER ||--o{ PRODUCT : supplies
    PRODUCT ||--o{ INVENTORY : has
    WAREHOUSE ||--o{ INVENTORY : stores

    CATEGORY {
        int CategoryID PK
        string CategoryName UK
    }
    SUPPLIER {
        int SupplierID PK
        string SupplierName
        string Phone UK
    }
    WAREHOUSE {
        int WarehouseID PK
        string WarehouseName UK
        string Location
    }
    PRODUCT {
        int ProductID PK
        string SKU UK
        string ProductName
        int CategoryID FK
        int SupplierID FK
        decimal UnitPrice
        boolean IsDiscontinued
    }
    INVENTORY {
        int ProductID PK, FK
        int WarehouseID PK, FK
        int Quantity
        datetime LastUpdated
    }
```

## Relationship summary
- One category can contain many products.
- One supplier can supply many products.
- One product can have inventory in multiple warehouses.
- One warehouse can store many products.
- Inventory uses a composite primary key: `ProductID` and `WarehouseID`.
