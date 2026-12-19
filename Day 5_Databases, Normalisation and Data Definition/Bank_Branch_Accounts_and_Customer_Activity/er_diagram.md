# Bank Branch Accounts – ER Diagram

```mermaid
erDiagram
    BRANCHES ||--o{ RELATIONSHIP_MANAGERS : employs
    BRANCHES ||--o{ ACCOUNTS : hosts
    RELATIONSHIP_MANAGERS ||--o{ ACCOUNTS : manages
    CUSTOMERS ||--o{ CUSTOMER_ACCOUNTS : linked_to
    ACCOUNTS ||--o{ CUSTOMER_ACCOUNTS : owned_by
    ACCOUNTS ||--o{ TRANSACTIONS : records

    BRANCHES {
        int BranchID PK
        string BranchCode UK
        string BranchName
        string Address
    }
    RELATIONSHIP_MANAGERS {
        int ManagerID PK
        string ManagerCode UK
        string ManagerName
        string Phone UK
        int BranchID FK
    }
    CUSTOMERS {
        int CustomerID PK
        string CustomerCode UK
        string CustomerName
        string Email UK
        string Phone UK
        string Address
    }
    ACCOUNTS {
        int AccountID PK
        string AccountNumber UK
        string AccountType
        int BranchID FK
        int ManagerID FK
        decimal Balance
        date OpenedDate
        string AccountStatus
    }
    CUSTOMER_ACCOUNTS {
        int CustomerID PK, FK
        int AccountID PK, FK
        string HolderRole
    }
    TRANSACTIONS {
        int TransactionID PK
        int AccountID FK
        datetime TransactionDate
        string TransactionType
        decimal Amount
        string Description
    }
```

## Normalisation to 3NF / BCNF

The original de-normalised sheet repeats customer, address, branch, manager and account details whenever an account has multiple transactions. This can cause update, insertion and deletion anomalies.

The data is separated into:
- `Branches`: branch details stored once.
- `RelationshipManagers`: manager details stored once, linked to their branch.
- `Customers`: customer details stored once.
- `Accounts`: account details, linked to a branch and manager.
- `CustomerAccounts`: resolves the many-to-many relationship for joint account holders.
- `Transactions`: each transaction is stored as a separate row.

Each table stores facts about one entity or relationship. Non-key attributes depend on the key, the whole key, and nothing but the key; this supports 3NF/BCNF.

## Keys

- Primary keys: `BranchID`, `ManagerID`, `CustomerID`, `AccountID`, `TransactionID`.
- Candidate keys: `BranchCode`, `ManagerCode`, `CustomerCode`, `Email`, `Phone`, and `AccountNumber` are unique alternate identifiers in their respective tables.
- Composite primary key: `CustomerAccounts(CustomerID, AccountID)`. Both columns together uniquely identify a customer-account ownership link and prevent duplicate links.
- `Accounts.AccountNumber` is a candidate key and is enforced with `UNIQUE`; `AccountID` is the chosen surrogate primary key.
