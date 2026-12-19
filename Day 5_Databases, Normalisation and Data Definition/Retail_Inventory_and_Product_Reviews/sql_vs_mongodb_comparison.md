# SQL Server vs MongoDB – Comparison

| Feature | SQL Server | MongoDB |
|---|---|---|
| Data model | Relational database | Document database |
| Storage | Tables, rows and columns | Collections and documents |
| Data format | Structured columns and data types | BSON documents (JSON-like) |
| Schema | Fixed schema | Flexible schema; validation is supported |
| Relationships | Primary keys and foreign keys | Embedded documents or references |
| Constraints | PK, FK, UNIQUE, CHECK and DEFAULT | Schema validation and application-level rules |
| Query language | T-SQL | MongoDB Query API |
| Transactions | ACID transactions | ACID transactions are supported |
| Best suited for | Structured data and related records | Flexible, document-based data |
| Assignment use | Categories, suppliers, products, warehouses and inventory | Product reviews |

## Conclusion
SQL Server is suitable for the retail inventory tables because they have clear relationships and require constraints. MongoDB is suitable for product reviews because each review can be stored as a flexible document.
