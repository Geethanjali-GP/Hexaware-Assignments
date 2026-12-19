# Hospital Patient Records – ER Diagram

```mermaid
erDiagram
    DEPARTMENT ||--o{ DOCTOR : includes
    PATIENT ||--o{ VISIT : attends
    DOCTOR ||--o{ VISIT : handles
    VISIT ||--|| BILLING : generates

    PATIENT {
        int PatientID PK
        string PatientCode UK
        string PatientName
        date DateOfBirth
        string Gender
        string Phone UK
        string Address
        string InsuranceID
    }
    DEPARTMENT {
        int DepartmentID PK
        string DepartmentName UK
        string Location
    }
    DOCTOR {
        int DoctorID PK
        string DoctorCode UK
        string DoctorName
        int DepartmentID FK
        string Specialization
        string Phone UK
    }
    VISIT {
        int VisitID PK
        int PatientID FK
        int DoctorID FK
        date VisitDate
        string Diagnosis
        string Prescription
        string Notes
        string VisitStatus
    }
    BILLING {
        int BillingID PK
        int VisitID FK, UK
        decimal BillAmount
        string PaymentStatus
    }
```

## Normalisation to Third Normal Form (3NF)

The original wide sheet repeats patient, doctor, department and billing details for each visit. The data is decomposed into five tables:

1. **Patient** – stores each patient's personal details once. Patient attributes depend on `PatientID`.
2. **Department** – stores each department once. Doctor records refer to the department through `DepartmentID`.
3. **Doctor** – stores doctor details once and references the doctor's department.
4. **Visit** – stores each patient consultation, including visit date, diagnosis, prescription and notes. It references one patient and one doctor.
5. **Billing** – stores the bill for a visit separately. `VisitID` is unique so each visit has at most one billing record.

This removes repeated descriptive data and avoids update, insertion and deletion anomalies. In each table, non-key attributes depend on the key, the whole key and nothing but the key.

## Three assumptions

1. Each visit is for exactly one patient and is handled by exactly one doctor; a patient and a doctor can each have many visits.
2. Each doctor belongs to one department; a department can include many doctors.
3. Each visit generates at most one billing record. A bill amount is non-negative, and a visit status defaults to `Open`.
