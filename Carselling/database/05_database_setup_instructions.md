# CarSelling Database Setup Instructions

## Overview
This document provides instructions for setting up the CarSelling database using SQL Server Management Studio (SSMS).

## Prerequisites
- SQL Server 2019 or later
- SQL Server Management Studio (SSMS)
- Appropriate permissions to create databases and tables

## Setup Steps

### 1. Create Database
Execute the `01_create_database.sql` script to create the CarsellingDB database:
```sql
-- Run this script in SSMS
-- File: 01_create_database.sql
```

### 2. Create Tables
Execute the `02_create_tables.sql` script to create all necessary tables:
```sql
-- Run this script after database creation
-- File: 02_create_tables.sql
```

### 3. Insert Sample Data (Optional)
Execute the `03_insert_sample_data.sql` script to populate the database with sample data:
```sql
-- Run this script to add sample data for testing
-- File: 03_insert_sample_data.sql
```

### 4. Create Stored Procedures
Execute the `04_create_procedures.sql` script to create stored procedures:
```sql
-- Run this script to create stored procedures
-- File: 04_create_procedures.sql
```

## Database Schema

### Tables
1. **users** - User accounts and authentication
2. **cars** - Car listings and details
3. **wishlists** - User wishlist entries

### Key Relationships
- Users can have multiple cars (one-to-many)
- Users can have multiple wishlist entries (one-to-many)
- Cars can be in multiple wishlists (one-to-many)

## Security Configuration

### Create Database User
```sql
-- Create a login for the application
CREATE LOGIN [carselling_app] WITH PASSWORD = 'YourSecurePassword123!';

-- Create user in the database
USE CarsellingDB;
CREATE USER [carselling_app] FOR LOGIN [carselling_app];

-- Grant necessary permissions
ALTER ROLE db_datareader ADD MEMBER [carselling_app];
ALTER ROLE db_datawriter ADD MEMBER [carselling_app];
```

### Grant Execute Permissions for Stored Procedures
```sql
-- Grant execute permission on stored procedures
GRANT EXECUTE ON dbo.sp_search_cars TO [carselling_app];
GRANT EXECUTE ON dbo.sp_get_distinct_makes TO [carselling_app];
GRANT EXECUTE ON dbo.sp_get_models_by_make TO [carselling_app];
GRANT EXECUTE ON dbo.sp_get_user_stats TO [carselling_app];
GRANT EXECUTE ON dbo.sp_get_car_stats TO [carselling_app];
GRANT EXECUTE ON dbo.sp_get_top_sellers TO [carselling_app];
GRANT EXECUTE ON dbo.sp_get_car_by_id TO [carselling_app];
GRANT EXECUTE ON dbo.sp_get_user_wishlist TO [carselling_app];
GRANT EXECUTE ON dbo.sp_is_in_wishlist TO [carselling_app];
GRANT EXECUTE ON dbo.sp_add_to_wishlist TO [carselling_app];
GRANT EXECUTE ON dbo.sp_remove_from_wishlist TO [carselling_app];
```

## Application Configuration

Update your `application.properties` file with the correct database connection details:

```properties
# Database Configuration
spring.datasource.url=jdbc:sqlserver://localhost:1433;databaseName=CarsellingDB;encrypt=false;trustServerCertificate=true;
spring.datasource.username=carselling_app
spring.datasource.password=YourSecurePassword123!
spring.datasource.driver-class-name=com.microsoft.sqlserver.jdbc.SQLServerDriver

# JPA Configuration
spring.jpa.hibernate.ddl-auto=validate
spring.jpa.show-sql=true
spring.jpa.properties.hibernate.dialect=org.hibernate.dialect.SQLServerDialect
spring.jpa.properties.hibernate.format_sql=true
```

## Testing the Database

### Verify Tables Exist
```sql
-- Check if tables were created
SELECT TABLE_NAME, TABLE_TYPE 
FROM INFORMATION_SCHEMA.TABLES 
WHERE TABLE_TYPE = 'BASE TABLE' 
ORDER BY TABLE_NAME;
```

### Verify Sample Data
```sql
-- Check sample data
SELECT COUNT(*) as user_count FROM users;
SELECT COUNT(*) as car_count FROM cars;
SELECT COUNT(*) as wishlist_count FROM wishlists;
```

### Test Stored Procedures
```sql
-- Test search procedure
EXEC dbo.sp_search_cars @make = 'Toyota', @page_number = 0, @page_size = 5;

-- Test distinct makes
EXEC dbo.sp_get_distinct_makes;

-- Test statistics
EXEC dbo.sp_get_user_stats;
EXEC dbo.sp_get_car_stats;
```

## Backup and Recovery

### Create Backup
```sql
-- Full backup
BACKUP DATABASE CarsellingDB 
TO DISK = 'C:\Backup\CarsellingDB_Full.bak'
WITH FORMAT, INIT, NAME = 'CarsellingDB-Full Database Backup';
```

### Restore Database
```sql
-- Restore from backup
RESTORE DATABASE CarsellingDB 
FROM DISK = 'C:\Backup\CarsellingDB_Full.bak'
WITH REPLACE, RECOVERY;
```

## Performance Optimization

### Indexes
The following indexes are created for optimal performance:
- Primary key indexes on all tables
- Foreign key indexes
- Search optimization indexes on frequently queried columns

### Statistics
SQL Server automatically creates and updates statistics. You can manually update them if needed:
```sql
-- Update all statistics
EXEC sp_updatestats;

-- Update specific table statistics
UPDATE STATISTICS dbo.users;
UPDATE STATISTICS dbo.cars;
UPDATE STATISTICS dbo.wishlists;
```

## Troubleshooting

### Common Issues
1. **Connection Issues**: Verify SQL Server is running and connection details are correct
2. **Permission Issues**: Ensure the application user has proper database permissions
3. **Performance Issues**: Check query execution plans and consider additional indexes

### Monitoring
```sql
-- Check active connections
SELECT 
    session_id,
    login_name,
    host_name,
    program_name,
    status
FROM sys.dm_exec_sessions
WHERE is_user_process = 1;

-- Check long-running queries
SELECT 
    r.session_id,
    r.status,
    r.command,
    r.cpu_time,
    r.total_elapsed_time,
    t.text
FROM sys.dm_exec_requests r
CROSS APPLY sys.dm_exec_sql_text(r.sql_handle) t
WHERE r.session_id > 50;
```

## Maintenance

### Regular Tasks
1. **Weekly**: Update statistics, check index fragmentation
2. **Monthly**: Review query performance, optimize slow queries
3. **Quarterly**: Review and update security settings

### Automated Maintenance
Consider setting up SQL Server Agent jobs for:
- Regular database backups
- Statistics updates
- Index maintenance
- Log file cleanup

## Security Best Practices
1. Use strong passwords for database users
2. Limit application user permissions to minimum required
3. Enable SQL Server auditing
4. Regularly review and update security settings
5. Use parameterized queries to prevent SQL injection
6. Enable Transparent Data Encryption (TDE) for sensitive data

## Contact Information
For database-related issues, contact your database administrator or refer to SQL Server documentation.
