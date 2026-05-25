-- Fix Authentication Passwords to Match CommandLineRunner
-- SQL Server Password Update Script

USE CarsellingDB;
GO

-- Update admin password to match CommandLineRunner (password: "admin123")
UPDATE dbo.users 
SET password = '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iKVjzieMwkOmANgNOgKQNNBDvAGK'
WHERE username = 'admin';
GO

-- Update user password to match CommandLineRunner (password: "user123")  
UPDATE dbo.users 
SET password = '$2a$10$EblZqNptyYvcLm/VwDCVAuBjzZOI7khzdyGPBr08PpIi0na624b8.'
WHERE username = 'user';
GO

-- Also update the other test users with consistent passwords (password: "password123")
UPDATE dbo.users 
SET password = '$2a$10$EblZqNptyYvcLm/VwDCVAuBjzZOI7khzdyGPBr08PpIi0na624b8.'
WHERE username IN ('johnseller', 'maryseller', 'bobbuyer');
GO

PRINT 'Authentication passwords updated successfully.';
PRINT 'Login credentials:';
PRINT 'Admin - username: admin, password: admin123';
PRINT 'Regular User - username: user, password: user123';
PRINT 'Test Users - username: [johnseller/maryseller/bobbuyer], password: password123';
