-- Fix Login Issue by Clearing Users and Letting CommandLineRunner Create Fresh Users
-- SQL Server Script

USE CarsellingDB;
GO

-- Clear existing users to let CommandLineRunner create fresh ones with correct password hashes
DELETE FROM dbo.wishlists;
DELETE FROM dbo.cars;
DELETE FROM dbo.users;
GO

-- Reset identity seeds
DBCC CHECKIDENT ('dbo.users', RESEED, 1);
DBCC CHECKIDENT ('dbo.cars', RESEED, 1);
DBCC CHECKIDENT ('dbo.wishlists', RESEED, 1);
GO

PRINT 'Database cleared for fresh user creation by CommandLineRunner.';
PRINT 'The application will create users with these credentials on startup:';
PRINT 'Admin - username: admin, password: admin123';
PRINT 'Regular User - username: user, password: user123';
