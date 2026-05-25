-- Delete All Data from Database
-- SQL Server Script to Clear All Tables

USE CarsellingDB;
GO

-- Disable foreign key constraints temporarily
ALTER TABLE dbo.wishlists NOCHECK CONSTRAINT ALL;
ALTER TABLE dbo.cars NOCHECK CONSTRAINT ALL;
GO

-- Delete all data from tables in correct order (child tables first)
DELETE FROM dbo.wishlists;
DELETE FROM dbo.cars;
DELETE FROM dbo.users;
GO

-- Re-enable foreign key constraints
ALTER TABLE dbo.wishlists CHECK CONSTRAINT ALL;
ALTER TABLE dbo.cars CHECK CONSTRAINT ALL;
GO

-- Reset identity seeds for all tables
DBCC CHECKIDENT ('dbo.users', RESEED, 0);
DBCC CHECKIDENT ('dbo.cars', RESEED, 0);
DBCC CHECKIDENT ('dbo.wishlists', RESEED, 0);
GO

-- Verify all tables are empty
PRINT 'Data deletion completed. Table counts:';
SELECT 'users' as TableName, COUNT(*) as RecordCount FROM dbo.users
UNION ALL
SELECT 'cars' as TableName, COUNT(*) as RecordCount FROM dbo.cars
UNION ALL
SELECT 'wishlists' as TableName, COUNT(*) as RecordCount FROM dbo.wishlists;
GO

PRINT 'All data has been successfully deleted from the database.';
PRINT 'Identity seeds have been reset to 0.';
PRINT 'Database is now ready for fresh data insertion.';
