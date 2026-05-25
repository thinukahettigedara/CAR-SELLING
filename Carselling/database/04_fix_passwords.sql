-- Fix Password Hashes for Sample Users
-- SQL Server Password Update Script

USE CarsellingDB;
GO

-- Update passwords with properly hashed BCrypt passwords
-- Password: "password" for all users (for testing purposes)
UPDATE dbo.users 
SET password = '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi.'
WHERE username IN ('admin', 'johnseller', 'maryseller', 'bobbuyer', 'user');
GO

-- Alternative: Set specific passwords for each user
-- admin: "admin123"
UPDATE dbo.users 
SET password = '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iKVjzieMwkOmANgNOgKQNNBDvAGK'
WHERE username = 'admin';
GO

-- johnseller: "password123"
UPDATE dbo.users 
SET password = '$2a$10$EblZqNptyYvcLm/VwDCVAuBjzZOI7khzdyGPBr08PpIi0na624b8.'
WHERE username = 'johnseller';
GO

-- maryseller: "password123"
UPDATE dbo.users 
SET password = '$2a$10$EblZqNptyYvcLm/VwDCVAuBjzZOI7khzdyGPBr08PpIi0na624b8.'
WHERE username = 'maryseller';
GO

-- bobbuyer: "password123"
UPDATE dbo.users 
SET password = '$2a$10$EblZqNptyYvcLm/VwDCVAuBjzZOI7khzdyGPBr08PpIi0na624b8.'
WHERE username = 'bobbuyer';
GO

-- user: "password123"
UPDATE dbo.users 
SET password = '$2a$10$EblZqNptyYvcLm/VwDCVAuBjzZOI7khzdyGPBr08PpIi0na624b8.'
WHERE username = 'user';
GO

PRINT 'Password hashes updated successfully.';
PRINT 'Login credentials:';
PRINT 'Admin - username: admin, password: admin123';
PRINT 'Users - username: [any user], password: password123';
