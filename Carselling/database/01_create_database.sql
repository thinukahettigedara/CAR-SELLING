-- Create Carselling Database
-- SQL Server Database Creation Script

-- Create database if it doesn't exist
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'CarsellingDB')
BEGIN
    CREATE DATABASE CarsellingDB;
    PRINT 'Database CarsellingDB created successfully.';
END
ELSE
BEGIN
    PRINT 'Database CarsellingDB already exists.';
END

GO

-- Use the CarsellingDB database
USE CarsellingDB;
GO

-- Create schema if it doesn't exist
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'carselling')
BEGIN
    EXEC('CREATE SCHEMA carselling');
    PRINT 'Schema carselling created successfully.';
END
GO

PRINT 'Database setup completed.';
