
-- Question 6 — Consultant Patient Statistics
CREATE VIEW vw_ConsultantPatientStatistics
AS
SELECT 
    C.Id AS ConsultantId,
    C.[Name] AS ConsultantName,
    C.Salary,
    COUNT(PCA.PatientId) AS AssignedPatientCount
FROM Consultants C
LEFT JOIN PatientConsultantAssignments PCA ON C.Id = PCA.ConsultantId
GROUP BY C.Id, C.[Name], C.Salary;
GO

---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
-- Question 7 — Find Consultants with More Than 5 Patients
SELECT ConsultantId, ConsultantName, Salary, AssignedPatientCount
FROM vw_ConsultantPatientStatistics
WHERE AssignedPatientCount > 5;
GO

---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
-- Question 8 — Create an Indexed Aggregate View
CREATE VIEW dbo.vw_IndexedConsultantPatientCount
WITH SCHEMABINDING
AS
SELECT 
    PCA.ConsultantId,
    COUNT_BIG(*) AS AssignedPatientCount
FROM dbo.PatientConsultantAssignments PCA
GROUP BY PCA.ConsultantId;
GO

CREATE UNIQUE CLUSTERED INDEX IX_vw_IndexedConsultantPatientCount_ConsultantId
ON dbo.vw_IndexedConsultantPatientCount (ConsultantId);
GO

---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
-- Question 9 — Query the Indexed Aggregate View
SELECT ConsultantId, AssignedPatientCount
FROM dbo.vw_IndexedConsultantPatientCount
WHERE AssignedPatientCount > 5;
GO

---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
-- Question 10 — Display All Views
SELECT 
    [name] AS ViewName,
    create_date AS CreationDate,
    modify_date AS ModificationDate
FROM sys.views;
GO

---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
-- Question 11 — Display a View Definition
EXEC sp_helptext 'vw_PatientInformation';
GO

---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
-- Question 12 — Alter a View
create or ALTER VIEW vw_PatientInformation
AS
SELECT 
    Id AS PatientId,
    [Name] AS PatientName,
    DOB
FROM Patients;
GO

---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
-- Question 13 — Drop a View
DROP VIEW IF EXISTS vw_ConsultantSalary;
GO
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
-- Question 14 — Patient Hospital Report
CREATE VIEW vw_PatientHospitalReport
AS
SELECT 
    P.Id AS PatientId,
    P.[Name] AS PatientName,
    P.DOB,
    W.[Name] AS WardName,
    C.[Name] AS ConsultantName
FROM Patients P
LEFT JOIN Wards W ON P.WardId = W.Id
LEFT JOIN PatientConsultantAssignments PCA ON P.Id = PCA.PatientId
LEFT JOIN Consultants C ON PCA.ConsultantId = C.Id;
GO
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
-- Question 15 — Search the Hospital Report
SELECT PatientId, PatientName, DOB, WardName, ConsultantName
FROM vw_PatientHospitalReport
WHERE ConsultantName IS NOT NULL;
GO
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
-- Question 16 — Display Patients by Ward
SELECT PatientName, WardName, ConsultantName
FROM vw_PatientHospitalReport
WHERE WardName = 'Cardiology';
GO
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
-- Question 17 — Most Patients per Consultant
SELECT TOP (1) WITH TIES
    ConsultantId,
    ConsultantName,
    AssignedPatientCount
FROM vw_ConsultantPatientStatistics
ORDER BY AssignedPatientCount DESC;
GO
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
-- Question 18 — View + Filtering
IF OBJECT_ID('dbo.vw_PatientAgeInformation', 'V') IS NOT NULL
BEGIN
    SELECT *
    FROM vw_PatientAgeInformation
    WHERE Age > 60;
END
ELSE
BEGIN
    PRINT 'View vw_PatientAgeInformation does not exist.';
END
GO
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
-- Question 19 — View + Sorting
SELECT ConsultantId, ConsultantName, Salary, AssignedPatientCount
FROM vw_ConsultantPatientStatistics
ORDER BY AssignedPatientCount DESC;
GO
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
-- Question 20 — View + Aggregation
IF OBJECT_ID('dbo.vw_PatientAgeInformation', 'V') IS NOT NULL
BEGIN
 SELECT 
    WardName,
    COUNT(*) AS PatientCount
FROM vw_PatientWardInformation
GROUP BY WardName;
END
ELSE
BEGIN
    PRINT 'View vw_PatientAgeInformation does not exist.';
END
GO
---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
-- Question 21 — Find Indexed Views
SELECT 
    S.[name] AS SchemaName,
    V.[name] AS ViewName,
    I.[name] AS IndexName,
    I.type_desc AS IndexType
FROM sys.views V
INNER JOIN sys.schemas S ON V.schema_id = S.schema_id
INNER JOIN sys.indexes I ON V.object_id = I.object_id
WHERE I.[name] IS NOT NULL;
GO