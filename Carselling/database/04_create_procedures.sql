-- Create Stored Procedures for Carselling Database
-- SQL Server Stored Procedures Script

USE CarsellingDB;
GO

-- Procedure to get cars with pagination and filtering
CREATE OR ALTER PROCEDURE dbo.sp_search_cars
    @make NVARCHAR(100) = NULL,
    @model NVARCHAR(100) = NULL,
    @year_from INT = NULL,
    @year_to INT = NULL,
    @price_min DECIMAL(12,2) = NULL,
    @price_max DECIMAL(12,2) = NULL,
    @mileage_max INT = NULL,
    @fuel_type NVARCHAR(50) = NULL,
    @transmission_type NVARCHAR(50) = NULL,
    @body_type NVARCHAR(50) = NULL,
    @sort_by NVARCHAR(50) = 'created_at',
    @sort_direction NVARCHAR(4) = 'DESC',
    @page_number INT = 0,
    @page_size INT = 10
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @sql NVARCHAR(MAX) = '
        SELECT c.id, c.make, c.model, c.year, c.price, c.description, c.mileage,
               c.fuel_type, c.transmission_type, c.body_type, c.engine_size, c.color,
               c.vin_number, c.available, c.image_url, c.seller_id, c.created_at,
               u.username as seller_name, u.full_name as seller_full_name
        FROM dbo.cars c
        INNER JOIN dbo.users u ON c.seller_id = u.id
        WHERE c.available = 1';
    
    -- Add filters
    IF @make IS NOT NULL
        SET @sql = @sql + ' AND c.make LIKE ''%' + @make + '%''';
    
    IF @model IS NOT NULL
        SET @sql = @sql + ' AND c.model LIKE ''%' + @model + '%''';
    
    IF @year_from IS NOT NULL
        SET @sql = @sql + ' AND c.year >= ' + CAST(@year_from AS NVARCHAR);
    
    IF @year_to IS NOT NULL
        SET @sql = @sql + ' AND c.year <= ' + CAST(@year_to AS NVARCHAR);
    
    IF @price_min IS NOT NULL
        SET @sql = @sql + ' AND c.price >= ' + CAST(@price_min AS NVARCHAR);
    
    IF @price_max IS NOT NULL
        SET @sql = @sql + ' AND c.price <= ' + CAST(@price_max AS NVARCHAR);
    
    IF @mileage_max IS NOT NULL
        SET @sql = @sql + ' AND c.mileage <= ' + CAST(@mileage_max AS NVARCHAR);
    
    IF @fuel_type IS NOT NULL
        SET @sql = @sql + ' AND c.fuel_type = ''' + @fuel_type + '''';
    
    IF @transmission_type IS NOT NULL
        SET @sql = @sql + ' AND c.transmission_type = ''' + @transmission_type + '''';
    
    IF @body_type IS NOT NULL
        SET @sql = @sql + ' AND c.body_type = ''' + @body_type + '''';
    
    -- Add ordering
    DECLARE @order_by NVARCHAR(100);
    SET @order_by = CASE @sort_by
        WHEN 'price' THEN 'c.price'
        WHEN 'year' THEN 'c.year'
        WHEN 'mileage' THEN 'c.mileage'
        WHEN 'make' THEN 'c.make'
        WHEN 'model' THEN 'c.model'
        ELSE 'c.created_at'
    END;
    
    SET @sql = @sql + ' ORDER BY ' + @order_by + ' ' + @sort_direction;
    
    -- Add pagination
    SET @sql = @sql + ' OFFSET ' + CAST(@page_number * @page_size AS NVARCHAR) + ' ROWS FETCH NEXT ' + CAST(@page_size AS NVARCHAR) + ' ROWS ONLY';
    
    EXEC sp_executesql @sql;
END;
GO

-- Procedure to get distinct makes
CREATE OR ALTER PROCEDURE dbo.sp_get_distinct_makes
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT DISTINCT make
    FROM dbo.cars
    WHERE available = 1
    ORDER BY make;
END;
GO

-- Procedure to get distinct models by make
CREATE OR ALTER PROCEDURE dbo.sp_get_models_by_make
    @make NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT DISTINCT model
    FROM dbo.cars
    WHERE available = 1 AND make = @make
    ORDER BY model;
END;
GO

-- Procedure to get user statistics
CREATE OR ALTER PROCEDURE dbo.sp_get_user_stats
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        COUNT(*) as total_users,
        COUNT(CASE WHEN role = 'USER' THEN 1 END) as regular_users,
        COUNT(CASE WHEN role = 'ADMIN' THEN 1 END) as admin_users,
        COUNT(CASE WHEN enabled = 1 THEN 1 END) as active_users,
        COUNT(CASE WHEN enabled = 0 THEN 1 END) as inactive_users
    FROM dbo.users;
END;
GO

-- Procedure to get car statistics
CREATE OR ALTER PROCEDURE dbo.sp_get_car_stats
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        COUNT(*) as total_cars,
        COUNT(CASE WHEN available = 1 THEN 1 END) as available_cars,
        COUNT(CASE WHEN available = 0 THEN 1 END) as sold_cars,
        AVG(price) as avg_price,
        MIN(price) as min_price,
        MAX(price) as max_price,
        AVG(mileage) as avg_mileage
    FROM dbo.cars;
END;
GO

-- Procedure to get top sellers
CREATE OR ALTER PROCEDURE dbo.sp_get_top_sellers
    @limit INT = 10
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT TOP (@limit)
        u.id,
        u.username,
        u.full_name,
        COUNT(c.id) as cars_listed,
        COUNT(CASE WHEN c.available = 1 THEN 1 END) as cars_available,
        AVG(c.price) as avg_price
    FROM dbo.users u
    LEFT JOIN dbo.cars c ON u.id = c.seller_id
    WHERE u.role = 'USER'
    GROUP BY u.id, u.username, u.full_name
    ORDER BY COUNT(c.id) DESC;
END;
GO

-- Procedure to get car by ID with seller info
CREATE OR ALTER PROCEDURE dbo.sp_get_car_by_id
    @car_id BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        c.id, c.make, c.model, c.year, c.price, c.description, c.mileage,
        c.fuel_type, c.transmission_type, c.body_type, c.engine_size, c.color,
        c.vin_number, c.available, c.image_url, c.seller_id, c.created_at, c.updated_at,
        u.username as seller_username, u.full_name as seller_full_name,
        u.email as seller_email, u.phone_number as seller_phone
    FROM dbo.cars c
    INNER JOIN dbo.users u ON c.seller_id = u.id
    WHERE c.id = @car_id;
END;
GO

-- Procedure to get user's wishlist with car details
CREATE OR ALTER PROCEDURE dbo.sp_get_user_wishlist
    @user_id BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        w.id as wishlist_id,
        w.created_at as added_to_wishlist,
        c.id, c.make, c.model, c.year, c.price, c.description, c.mileage,
        c.fuel_type, c.transmission_type, c.body_type, c.engine_size, c.color,
        c.vin_number, c.available, c.image_url,
        u.username as seller_name, u.full_name as seller_full_name
    FROM dbo.wishlists w
    INNER JOIN dbo.cars c ON w.car_id = c.id
    INNER JOIN dbo.users u ON c.seller_id = u.id
    WHERE w.user_id = @user_id AND c.available = 1
    ORDER BY w.created_at DESC;
END;
GO

-- Procedure to check if car is in user's wishlist
CREATE OR ALTER PROCEDURE dbo.sp_is_in_wishlist
    @user_id BIGINT,
    @car_id BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT CASE 
        WHEN EXISTS (
            SELECT 1 FROM dbo.wishlists 
            WHERE user_id = @user_id AND car_id = @car_id
        ) THEN 1 
        ELSE 0 
    END as in_wishlist;
END;
GO

-- Procedure to add to wishlist
CREATE OR ALTER PROCEDURE dbo.sp_add_to_wishlist
    @user_id BIGINT,
    @car_id BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        IF NOT EXISTS (
            SELECT 1 FROM dbo.wishlists 
            WHERE user_id = @user_id AND car_id = @car_id
        )
        BEGIN
            INSERT INTO dbo.wishlists (user_id, car_id)
            VALUES (@user_id, @car_id);
            
            SELECT 1 as success, 'Car added to wishlist successfully' as message;
        END
        ELSE
        BEGIN
            SELECT 0 as success, 'Car already in wishlist' as message;
        END
    END TRY
    BEGIN CATCH
        SELECT 0 as success, ERROR_MESSAGE() as message;
    END CATCH
END;
GO

-- Procedure to remove from wishlist
CREATE OR ALTER PROCEDURE dbo.sp_remove_from_wishlist
    @user_id BIGINT,
    @car_id BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        DELETE FROM dbo.wishlists
        WHERE user_id = @user_id AND car_id = @car_id;
        
        SELECT 1 as success, 'Car removed from wishlist successfully' as message;
    END TRY
    BEGIN CATCH
        SELECT 0 as success, ERROR_MESSAGE() as message;
    END CATCH
END;
GO

PRINT 'Stored procedures created successfully.';
