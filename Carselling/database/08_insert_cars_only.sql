-- Insert Sample Cars Only (Users already exist)
-- SQL Server Script

USE CarsellingDB;
GO

-- Get user IDs for foreign key references
DECLARE @admin_id BIGINT, @user_id BIGINT;
SELECT @admin_id = id FROM dbo.users WHERE username = 'admin';
SELECT @user_id = id FROM dbo.users WHERE username = 'user';

-- Insert sample cars
INSERT INTO dbo.cars (make, model, year, price, description, mileage, fuel_type, transmission_type, body_type, engine_size, color, vin_number, available, seller_id, image_url) VALUES
('Toyota', 'Camry', 2022, 25000.00, 'Excellent condition, low mileage, well maintained', 15000, 'Petrol', 'Automatic', 'Sedan', '2.5L', 'Silver', '1HGBH41JXMN109186', 1, @admin_id, 'https://example.com/toyota-camry.jpg'),
('Honda', 'Civic', 2021, 22000.00, 'Great fuel economy, clean interior', 25000, 'Petrol', 'Manual', 'Sedan', '1.5L Turbo', 'Blue', '2HGBH41JXMN109187', 1, @admin_id, 'https://example.com/honda-civic.jpg'),
('Ford', 'Mustang', 2020, 35000.00, 'Powerful V8 engine, perfect condition', 18000, 'Petrol', 'Automatic', 'Coupe', '5.0L V8', 'Red', '3HGBH41JXMN109188', 1, @admin_id, 'https://example.com/ford-mustang.jpg'),
('BMW', 'X5', 2023, 55000.00, 'Luxury SUV, premium features', 8000, 'Petrol', 'Automatic', 'SUV', '3.0L Turbo', 'Black', '4HGBH41JXMN109189', 1, @admin_id, 'https://example.com/bmw-x5.jpg'),
('Mercedes-Benz', 'C-Class', 2022, 45000.00, 'Elegant sedan, advanced safety features', 12000, 'Petrol', 'Automatic', 'Sedan', '2.0L Turbo', 'White', '5HGBH41JXMN109190', 1, @admin_id, 'https://example.com/mercedes-c-class.jpg'),
('Audi', 'A4', 2021, 38000.00, 'Premium German engineering, Quattro all-wheel drive', 20000, 'Petrol', 'Automatic', 'Sedan', '2.0L Turbo', 'Gray', '6HGBH41JXMN109191', 1, @admin_id, 'https://example.com/audi-a4.jpg'),
('Volkswagen', 'Golf', 2022, 28000.00, 'Reliable hatchback, great for city driving', 16000, 'Petrol', 'Manual', 'Hatchback', '1.4L Turbo', 'White', '7HGBH41JXMN109192', 1, @admin_id, 'https://example.com/vw-golf.jpg'),
('Nissan', 'Altima', 2020, 20000.00, 'Comfortable sedan, good value', 30000, 'Petrol', 'CVT', 'Sedan', '2.5L', 'Silver', '8HGBH41JXMN109193', 1, @admin_id, 'https://example.com/nissan-altima.jpg'),
('Hyundai', 'Tucson', 2023, 32000.00, 'Modern SUV with great warranty', 10000, 'Petrol', 'Automatic', 'SUV', '2.5L', 'Blue', '9HGBH41JXMN109194', 1, @admin_id, 'https://example.com/hyundai-tucson.jpg'),
('Kia', 'Sportage', 2022, 29000.00, 'Stylish crossover, feature-rich', 14000, 'Petrol', 'Automatic', 'SUV', '2.0L', 'Red', '10HGBH41JXMN109195', 1, @admin_id, 'https://example.com/kia-sportage.jpg');
GO

-- Insert sample wishlist entries for the regular user
INSERT INTO dbo.wishlists (user_id, car_id) VALUES
(@user_id, 1),  -- User likes Toyota Camry
(@user_id, 3),  -- User likes Ford Mustang
(@user_id, 5),  -- User likes Mercedes C-Class
(@user_id, 9);  -- User likes Hyundai Tucson
GO

PRINT 'Sample cars and wishlist data inserted successfully.';
PRINT 'Cars available: 10';
PRINT 'Wishlist entries: 4';
