-- Insert Sample Data for Carselling Database
-- SQL Server Sample Data Script

USE CarsellingDB;
GO

-- Insert sample users
INSERT INTO dbo.users (username, password, email, full_name, phone_number, role, enabled) VALUES
('admin', '$2a$10$YourHashedPasswordHere', 'admin@carselling.com', 'Admin User', '1234567890', 'ADMIN', 1),
('johnseller', '$2a$10$YourHashedPasswordHere', 'john@example.com', 'John Seller', '2345678901', 'USER', 1),
('maryseller', '$2a$10$YourHashedPasswordHere', 'mary@example.com', 'Mary Seller', '3456789012', 'USER', 1),
('bobbuyer', '$2a$10$YourHashedPasswordHere', 'bob@example.com', 'Bob Buyer', '4567890123', 'USER', 1);
GO

-- Insert sample cars
INSERT INTO dbo.cars (make, model, year, price, description, mileage, fuel_type, transmission_type, body_type, engine_size, color, vin_number, available, seller_id, image_url) VALUES
('Toyota', 'Camry', 2022, 25000.00, 'Excellent condition, low mileage, well maintained', 15000, 'Petrol', 'Automatic', 'Sedan', '2.5L', 'Silver', '1HGBH41JXMN109186', 1, 2, 'https://example.com/toyota-camry.jpg'),
('Honda', 'Civic', 2021, 22000.00, 'Great fuel economy, clean interior', 25000, 'Petrol', 'Manual', 'Sedan', '1.5L Turbo', 'Blue', '2HGBH41JXMN109187', 1, 2, 'https://example.com/honda-civic.jpg'),
('Ford', 'Mustang', 2020, 35000.00, 'Powerful V8 engine, perfect condition', 18000, 'Petrol', 'Automatic', 'Coupe', '5.0L V8', 'Red', '3HGBH41JXMN109188', 1, 3, 'https://example.com/ford-mustang.jpg'),
('BMW', 'X5', 2023, 55000.00, 'Luxury SUV, premium features', 8000, 'Petrol', 'Automatic', 'SUV', '3.0L Turbo', 'Black', '4HGBH41JXMN109189', 1, 3, 'https://example.com/bmw-x5.jpg'),
('Mercedes-Benz', 'C-Class', 2022, 45000.00, 'Elegant sedan, advanced safety features', 12000, 'Petrol', 'Automatic', 'Sedan', '2.0L Turbo', 'White', '5HGBH41JXMN109190', 1, 3, 'https://example.com/mercedes-c-class.jpg'),
('Audi', 'A4', 2021, 38000.00, 'Premium German engineering, Quattro all-wheel drive', 20000, 'Petrol', 'Automatic', 'Sedan', '2.0L Turbo', 'Gray', '6HGBH41JXMN109191', 1, 2, 'https://example.com/audi-a4.jpg'),
('Volkswagen', 'Golf', 2022, 28000.00, 'Reliable hatchback, great for city driving', 16000, 'Petrol', 'Manual', 'Hatchback', '1.4L Turbo', 'White', '7HGBH41JXMN109192', 1, 2, 'https://example.com/vw-golf.jpg'),
('Nissan', 'Altima', 2020, 20000.00, 'Comfortable sedan, good value', 30000, 'Petrol', 'CVT', 'Sedan', '2.5L', 'Silver', '8HGBH41JXMN109193', 1, 2, 'https://example.com/nissan-altima.jpg'),
('Hyundai', 'Tucson', 2023, 32000.00, 'Modern SUV with great warranty', 10000, 'Petrol', 'Automatic', 'SUV', '2.5L', 'Blue', '9HGBH41JXMN109194', 1, 3, 'https://example.com/hyundai-tucson.jpg'),
('Kia', 'Sportage', 2022, 29000.00, 'Stylish crossover, feature-rich', 14000, 'Petrol', 'Automatic', 'SUV', '2.0L', 'Red', '10HGBH41JXMN109195', 1, 3, 'https://example.com/kia-sportage.jpg');
GO

-- Insert sample wishlist entries
INSERT INTO dbo.wishlists (user_id, car_id) VALUES
(4, 1),  -- Bob buyer likes Toyota Camry
(4, 3),  -- Bob buyer likes Ford Mustang
(4, 5),  -- Bob buyer likes Mercedes C-Class
(4, 9);  -- Bob buyer likes Hyundai Tucson
GO

-- Insert additional cars for testing search functionality
INSERT INTO dbo.cars (make, model, year, price, description, mileage, fuel_type, transmission_type, body_type, engine_size, color, vin_number, available, seller_id, image_url) VALUES
('Toyota', 'Corolla', 2021, 23000.00, 'Reliable compact car, excellent fuel economy', 22000, 'Petrol', 'CVT', 'Sedan', '1.8L', 'White', '11HGBH41JXMN109196', 1, 2, 'https://example.com/toyota-corolla.jpg'),
('Honda', 'Accord', 2022, 27000.00, 'Spacious family sedan, great reliability', 18000, 'Petrol', 'Automatic', 'Sedan', '1.5L Turbo', 'Black', '12HGBH41JXMN109197', 1, 2, 'https://example.com/honda-accord.jpg'),
('Ford', 'F-150', 2021, 40000.00, 'Powerful pickup truck, perfect for work', 25000, 'Petrol', 'Automatic', 'Truck', '3.5L V6', 'Blue', '13HGBH41JXMN109198', 1, 3, 'https://example.com/ford-f150.jpg'),
('Chevrolet', 'Silverado', 2020, 38000.00, 'Heavy-duty truck, excellent towing capacity', 35000, 'Petrol', 'Automatic', 'Truck', '5.3L V8', 'Red', '14HGBH41JXMN109199', 1, 3, 'https://example.com/chevy-silverado.jpg'),
('Jeep', 'Wrangler', 2022, 35000.00, 'Off-road capable, iconic design', 12000, 'Petrol', 'Manual', 'SUV', '3.6L V6', 'Green', '15HGBH41JXMN109200', 1, 2, 'https://example.com/jeep-wrangler.jpg'),
('Subaru', 'Outback', 2021, 30000.00, 'All-wheel drive wagon, perfect for adventures', 20000, 'Petrol', 'CVT', 'Wagon', '2.5L', 'Silver', '16HGBH41JXMN109201', 1, 2, 'https://example.com/subaru-outback.jpg'),
('Mazda', 'CX-5', 2022, 31000.00, 'Stylish crossover, premium interior', 15000, 'Petrol', 'Automatic', 'SUV', '2.5L', 'Red', '17HGBH41JXMN109202', 1, 3, 'https://example.com/mazda-cx5.jpg'),
('Lexus', 'RX', 2023, 52000.00, 'Luxury SUV, exceptional comfort', 8000, 'Petrol', 'Automatic', 'SUV', '3.5L V6', 'Black', '18HGBH41JXMN109203', 1, 3, 'https://example.com/lexus-rx.jpg'),
('Tesla', 'Model 3', 2022, 45000.00, 'Electric sedan, cutting-edge technology', 5000, 'Electric', 'Automatic', 'Sedan', 'Electric', 'White', '19HGBH41JXMN109204', 1, 2, 'https://example.com/tesla-model3.jpg'),
('Toyota', 'Prius', 2021, 24000.00, 'Hybrid efficiency, eco-friendly', 30000, 'Hybrid', 'CVT', 'Sedan', '1.8L Hybrid', 'Blue', '20HGBH41JXMN109205', 1, 2, 'https://example.com/toyota-prius.jpg');
GO

PRINT 'Sample data inserted successfully.';
