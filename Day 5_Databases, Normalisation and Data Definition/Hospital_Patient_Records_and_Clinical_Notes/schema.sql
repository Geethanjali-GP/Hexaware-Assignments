-- Day 5 Set 3: Hospital Patient Records and Clinical Notes
-- SQL Server database and normalized tables.

IF DB_ID('HospitalRecordsDB') IS NULL
    CREATE DATABASE HospitalRecordsDB;
GO
USE HospitalRecordsDB;
GO

-- Drop child tables first so this script can be rerun.
DROP TABLE IF EXISTS dbo.VisitBilling;
DROP TABLE IF EXISTS dbo.Visit;
DROP TABLE IF EXISTS dbo.Doctor;
DROP TABLE IF EXISTS dbo.Department;
DROP TABLE IF EXISTS dbo.Patient;
GO

CREATE TABLE dbo.Patient (
    PatientID INT IDENTITY(1,1) PRIMARY KEY,
    PatientCode VARCHAR(15) NOT NULL UNIQUE,
    PatientName VARCHAR(100) NOT NULL,
    DateOfBirth DATE NOT NULL,
    Gender VARCHAR(15) NOT NULL CHECK (Gender IN ('Female', 'Male', 'Other')),
    Phone VARCHAR(20) NOT NULL UNIQUE,
    Address VARCHAR(250) NOT NULL
);

CREATE TABLE dbo.Department (
    DepartmentID INT IDENTITY(1,1) PRIMARY KEY,
    DepartmentName VARCHAR(100) NOT NULL UNIQUE,
    Location VARCHAR(100) NOT NULL
);

CREATE TABLE dbo.Doctor (
    DoctorID INT IDENTITY(1,1) PRIMARY KEY,
    DoctorCode VARCHAR(15) NOT NULL UNIQUE,
    DoctorName VARCHAR(100) NOT NULL,
    DepartmentID INT NOT NULL,
    Specialization VARCHAR(100) NOT NULL,
    Phone VARCHAR(20) NOT NULL UNIQUE,
    CONSTRAINT FK_Doctor_Department FOREIGN KEY (DepartmentID)
        REFERENCES dbo.Department(DepartmentID)
        ON UPDATE CASCADE ON DELETE NO ACTION
);

CREATE TABLE dbo.Visit (
    VisitID INT IDENTITY(1,1) PRIMARY KEY,
    PatientID INT NOT NULL,
    DoctorID INT NOT NULL,
    VisitDate DATE NOT NULL CHECK (VisitDate <= CONVERT(date, GETDATE())),
    Diagnosis VARCHAR(250) NOT NULL,
    Prescription VARCHAR(500) NULL,
    Notes VARCHAR(1000) NULL,
    VisitStatus VARCHAR(20) NOT NULL
        CONSTRAINT DF_Visit_Status DEFAULT ('Open')
        CHECK (VisitStatus IN ('Open', 'Completed', 'Cancelled')),
    CONSTRAINT FK_Visit_Patient FOREIGN KEY (PatientID)
        REFERENCES dbo.Patient(PatientID)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT FK_Visit_Doctor FOREIGN KEY (DoctorID)
        REFERENCES dbo.Doctor(DoctorID)
        ON UPDATE CASCADE ON DELETE NO ACTION
);

CREATE TABLE dbo.VisitBilling (
    BillingID INT IDENTITY(1,1) PRIMARY KEY,
    VisitID INT NOT NULL UNIQUE,
    BillAmount DECIMAL(12,2) NOT NULL,
    PaymentStatus VARCHAR(20) NOT NULL DEFAULT ('Pending')
        CHECK (PaymentStatus IN ('Pending', 'Paid', 'Partially Paid')),
    CONSTRAINT CK_Billing_BillAmount CHECK (BillAmount >= 0),
    CONSTRAINT FK_Billing_Visit FOREIGN KEY (VisitID)
        REFERENCES dbo.Visit(VisitID)
        ON UPDATE CASCADE ON DELETE CASCADE
);
GO
