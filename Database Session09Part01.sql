---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
-- Question 1 — Commit a Patient Update
BEGIN TRANSACTION;

UPDATE Patients
SET WardId = 2
WHERE Id = 1;

COMMIT TRANSACTION;

---------------------------------------------------------------------------------
---------------------------------------------------------------------------------
-- Question 2 — Rollback a Consultant Salary Update
BEGIN TRANSACTION;

UPDATE Consultants
SET Salary = Salary + 5000
WHERE Id = 1;

ROLLBACK TRANSACTION;

---------------------------------------------------------------------------------
---------------------------------------------------------------------------------

-- Question 3 — Commit Multiple Related Updates
BEGIN TRANSACTION;

UPDATE Patients
SET WardId = 3
WHERE Id = 1;

UPDATE Nurses
SET ServesInWardId = 3
WHERE Number = 1;

COMMIT TRANSACTION;

---------------------------------------------------------------------------------
---------------------------------------------------------------------------------

-- Question 4 — Use a Savepoint
BEGIN TRANSACTION;

-- 1. Assign patient Id = 1 to ward 2
UPDATE Patients
SET WardId = 2
WHERE Id = 1;

-- 2. Create savepoint
SAVE TRANSACTION PatientUpdate;

-- 3. Temporary name change
UPDATE Patients
SET [Name] = 'Temporary Patient Name'
WHERE Id = 1;

-- 4. Roll back only to the savepoint (cancels name change, keeps ward change)
ROLLBACK TRANSACTION PatientUpdate;

-- 5. Commit the transaction
COMMIT TRANSACTION;

---------------------------------------------------------------------------------
---------------------------------------------------------------------------------

-- Question 5 — Transaction with TRY/CATCH
BEGIN TRY
    BEGIN TRANSACTION;

    UPDATE Consultants
    SET Salary = Salary + 3000
    WHERE Id = 1;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    SELECT 
        ERROR_NUMBER() AS ErrorNumber,
        ERROR_MESSAGE() AS ErrorMessage;
END CATCH;

---------------------------------------------------------------------------------
---------------------------------------------------------------------------------