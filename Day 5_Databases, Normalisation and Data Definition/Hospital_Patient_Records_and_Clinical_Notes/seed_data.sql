-- Day 5 Set 3: sample records, ALTER TABLE, CRUD and retrieval queries.
USE HospitalRecordsDB;
GO

INSERT INTO dbo.Patient
(PatientCode, PatientName, DateOfBirth, Gender, Phone, Address) VALUES
('P001','Anitha R','1990-04-12','Female','9200000001','Coimbatore'),
('P002','Bharath K','1985-08-20','Male','9200000002','Tiruppur'),
('P003','Chitra S','2001-02-15','Female','9200000003','Erode'),
('P004','Deepak M','1978-11-05','Male','9200000004','Salem'),
('P005','Farzana A','1995-06-22','Female','9200000005','Coimbatore'),
('P006','Gokul P','1988-09-09','Male','9200000006','Pollachi'),
('P007','Harini V','2010-01-18','Female','9200000007','Coimbatore'),
('P008','Imran S','1969-12-30','Male','9200000008','Mettupalayam');

INSERT INTO dbo.Department (DepartmentName, Location) VALUES
('Cardiology','Block A'),('Neurology','Block B'),
('Orthopedics','Block C'),('General Medicine','Block D');

INSERT INTO dbo.Doctor
(DoctorCode, DoctorName, DepartmentID, Specialization, Phone) VALUES
('D001','Dr. Kumar',1,'Cardiology','9300000001'),
('D002','Dr. Meena',1,'Cardiology','9300000002'),
('D003','Dr. Raj',2,'Neurology','9300000003'),
('D004','Dr. Priya',2,'Neurology','9300000004'),
('D005','Dr. Suresh',3,'Orthopedics','9300000005'),
('D006','Dr. Nila',4,'General Medicine','9300000006');

INSERT INTO dbo.Visit
(PatientID, DoctorID, VisitDate, Diagnosis, Prescription, Notes, VisitStatus) VALUES
(1,1,'2026-12-02','Hypertension','Amlodipine 5mg','Blood pressure review','Open'),
(2,2,'2026-12-04','Chest pain','ECG advised','Review after ECG','Completed'),
(3,3,'2026-11-10','Migraine','Pain relief medication','Headache for three days','Open'),
(4,5,'2026-10-18','Knee pain','Physiotherapy','Pain while walking','Completed'),
(5,6,'2026-12-08','Fever','Paracetamol','Two days fever','Open'),
(6,4,'2026-09-15','Migraine','Medication review','Follow-up consultation','Completed'),
(7,1,'2026-12-11','Palpitations','ECG advised','Monitor symptoms','Open'),
(8,5,'2026-11-22','Back pain','Exercise and rest','Lower back discomfort','Open'),
(1,6,'2026-10-05','Seasonal allergy','Antihistamine','Mild symptoms','Completed'),
(2,3,'2026-12-14','Headache','Hydration advised','No other symptoms','Open');

INSERT INTO dbo.VisitBilling (VisitID, BillAmount, PaymentStatus) VALUES
(1,750.00,'Pending'),(2,1200.00,'Paid'),(3,600.00,'Pending'),
(4,900.00,'Paid'),(5,500.00,'Pending'),(6,650.00,'Paid'),
(7,800.00,'Pending'),(8,700.00,'Paid'),(9,450.00,'Paid'),
(10,550.00,'Pending');

-- ALTER TABLE: add an optional insurance identifier to Patient.
ALTER TABLE dbo.Patient
ADD InsuranceID VARCHAR(30) NULL;
-- Effect: existing patient records remain valid; InsuranceID is NULL until populated.

UPDATE dbo.Patient
SET InsuranceID = 'INS-10001'
WHERE PatientID = 1;

-- ALTER TABLE: rename VisitBilling to Billing.
EXEC sp_rename 'dbo.VisitBilling', 'Billing';
-- Effect: the table keeps its rows and constraints; its table name changes to Billing.
-- Queries and applications using the old table name must be updated.

-- ALTER TABLE: drop the non-negative bill amount CHECK constraint.
ALTER TABLE dbo.Billing
DROP CONSTRAINT CK_Billing_BillAmount;
-- Effect: SQL Server no longer enforces the non-negative bill amount rule on Billing.
-- The constraint is dropped for demonstration; the original rule is documented in schema.sql.

-- INSERT example.
INSERT INTO dbo.Patient
(PatientCode, PatientName, DateOfBirth, Gender, Phone, Address, InsuranceID)
VALUES ('P009','Jeeva N','1998-03-14','Female','9200000009','Coimbatore','INS-10009');

INSERT INTO dbo.Visit
(PatientID, DoctorID, VisitDate, Diagnosis, Prescription, Notes)
VALUES (9,6,'2026-12-16','Common cold','Rest and fluids','New patient visit');

INSERT INTO dbo.Billing (VisitID, BillAmount, PaymentStatus)
VALUES (11,400.00,'Pending');

-- UPDATE example.
UPDATE dbo.Billing
SET PaymentStatus = 'Paid'
WHERE VisitID = 11;

-- DELETE example: remove the test billing row and its visit.
DELETE FROM dbo.Billing WHERE VisitID = 11;
DELETE FROM dbo.Visit WHERE PatientID = 9;
DELETE FROM dbo.Patient WHERE PatientID = 9;

-- Retrieve patients who visited during a given month.
DECLARE @MonthStart DATE = '2026-12-01';
DECLARE @NextMonth DATE = DATEADD(MONTH, 1, @MonthStart);

SELECT p.PatientID, p.PatientName, v.VisitDate, v.Diagnosis
FROM dbo.Patient AS p
INNER JOIN dbo.Visit AS v ON p.PatientID = v.PatientID
WHERE v.VisitDate >= @MonthStart
  AND v.VisitDate < @NextMonth;

-- Retrieve doctors in a department using WHERE and LIKE.
SELECT d.DoctorID, d.DoctorName, dep.DepartmentName, d.Specialization
FROM dbo.Doctor AS d
INNER JOIN dbo.Department AS dep ON d.DepartmentID = dep.DepartmentID
WHERE dep.DepartmentName LIKE '%Cardio%';

-- Display visits and billing details.
SELECT v.VisitID, p.PatientName, d.DoctorName, dep.DepartmentName,
       v.VisitDate, v.Diagnosis, b.BillAmount, b.PaymentStatus
FROM dbo.Visit AS v
INNER JOIN dbo.Patient AS p ON v.PatientID = p.PatientID
INNER JOIN dbo.Doctor AS d ON v.DoctorID = d.DoctorID
INNER JOIN dbo.Department AS dep ON d.DepartmentID = dep.DepartmentID
LEFT JOIN dbo.Billing AS b ON v.VisitID = b.VisitID
ORDER BY v.VisitDate;
GO
