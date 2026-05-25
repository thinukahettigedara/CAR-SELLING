-- Create Tables for Carselling Database
-- SQL Server Table Creation Script

USE CarsellingDB;
GO

-- Drop tables if they exist (for fresh setup)
IF OBJECT_ID('dbo.wishlists', 'U') IS NOT NULL
    DROP TABLE dbo.wishlists;
IF OBJECT_ID('dbo.cars', 'U') IS NOT NULL
    DROP TABLE dbo.cars;
IF OBJECT_ID('dbo.users', 'U') IS NOT NULL
    DROP TABLE dbo.users;
GO

-- Create Users table
CREATE TABLE dbo.users (
    id BIGINT IDENTITY(1,1) PRIMARY KEY,
    username NVARCHAR(50) NOT NULL UNIQUE,
    password NVARCHAR(255) NOT NULL,
    email NVARCHAR(100) NOT NULL UNIQUE,
    full_name NVARCHAR(100) NULL,
    phone_number NVARCHAR(20) NULL,
    role NVARCHAR(20) NOT NULL DEFAULT 'USER',
    enabled BIT NOT NULL DEFAULT 1,
    created_at DATETIME2 NOT NULL DEFAULT GETDATE(),
    updated_at DATETIME2 NOT NULL DEFAULT GETDATE()
);
GO

-- Create Cars table
CREATE TABLE dbo.cars (
    id BIGINT IDENTITY(1,1) PRIMARY KEY,
    make NVARCHAR(100) NOT NULL,
    model NVARCHAR(100) NOT NULL,
    year INT NOT NULL,
    price DECIMAL(12,2) NOT NULL,
    description NVARCHAR(1000) NULL,
    mileage INT NOT NULL,
    fuel_type NVARCHAR(50) NULL,
    transmission_type NVARCHAR(50) NULL,
    body_type NVARCHAR(50) NULL,
    engine_size NVARCHAR(50) NULL,
    color NVARCHAR(50) NULL,
    vin_number NVARCHAR(50) NULL,
    available BIT NOT NULL DEFAULT 1,
    image_url NVARCHAR(500) NULL,
    seller_id BIGINT NOT NULL,
    created_at DATETIME2 NOT NULL DEFAULT GETDATE(),
    updated_at DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_cars_seller FOREIGN KEY (seller_id) REFERENCES dbo.users(id) ON DELETE CASCADE
);
GO

-- Create Wishlists table
CREATE TABLE dbo.wishlists (
    id BIGINT IDENTITY(1,1) PRIMARY KEY,
    user_id BIGINT NOT NULL,
    car_id BIGINT NOT NULL,
    created_at DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_wishlists_user FOREIGN KEY (user_id) REFERENCES dbo.users(id) ON DELETE CASCADE,
    CONSTRAINT FK_wishlists_car FOREIGN KEY (car_id) REFERENCES dbo.cars(id) ON DELETE NO ACTION,
    CONSTRAINT UQ_wishlists_user_car UNIQUE (user_id, car_id)
);
GO

-- Create indexes for better performance
CREATE INDEX IX_users_username ON dbo.users(username);
CREATE INDEX IX_users_email ON dbo.users(email);
CREATE INDEX IX_users_role ON dbo.users(role);
CREATE INDEX IX_users_enabled ON dbo.users(enabled);
GO

CREATE INDEX IX_cars_make ON dbo.cars(make);
CREATE INDEX IX_cars_model ON dbo.cars(model);
CREATE INDEX IX_cars_year ON dbo.cars(year);
CREATE INDEX IX_cars_price ON dbo.cars(price);
CREATE INDEX IX_cars_available ON dbo.cars(available);
CREATE INDEX IX_cars_seller_id ON dbo.cars(seller_id);
CREATE INDEX IX_cars_created_at ON dbo.cars(created_at);
GO

CREATE INDEX IX_wishlists_user_id ON dbo.wishlists(user_id);
CREATE INDEX IX_wishlists_car_id ON dbo.wishlists(car_id);
GO

-- Create triggers for updated_at timestamp
CREATE TRIGGER TR_users_update_timestamp
ON dbo.users
AFTER UPDATE
AS
BEGIN
    UPDATE dbo.users
    SET updated_at = GETDATE()
    WHERE id IN (SELECT id FROM inserted);
END;
GO

CREATE TRIGGER TR_cars_update_timestamp
ON dbo.cars
AFTER UPDATE
AS
BEGIN
    UPDATE dbo.cars
    SET updated_at = GETDATE()
    WHERE id IN (SELECT id FROM inserted);
END;
GO

PRINT 'All tables created successfully.';
