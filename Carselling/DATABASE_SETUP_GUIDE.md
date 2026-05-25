# Database Setup Guide for CarSelling Application

## Quick Fix - Run with H2 In-Memory Database (Recommended for Testing)

### Option 1: Use H2 Database (Easiest)
Run the application with H2 database to test immediately:

```bash
# Run with H2 profile
mvn spring-boot:run -Dspring-boot.run.profiles=h2
```

Or set the active profile in application.properties:
```properties
spring.profiles.active=h2
```

The H2 console will be available at: `http://localhost:8080/h2-console`
- JDBC URL: `jdbc:h2:mem:testdb`
- Username: `sa`
- Password: (leave blank)

### Option 2: Fix SQL Server Connection

## SQL Server Setup Steps

### 1. Verify SQL Server is Running
```bash
# Check SQL Server service status
net start mssqlserver
# or
Get-Service -Name "MSSQL*" | Select-Object Name, Status
```

### 2. Create the Database
Open SQL Server Management Studio (SSMS) and run:

```sql
-- Create database
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'CarsellingDB')
BEGIN
    CREATE DATABASE CarsellingDB;
    PRINT 'Database CarsellingDB created successfully.';
END
```

### 3. Verify Login Credentials
Ensure the 'sa' account is enabled and the password is correct:

```sql
-- Check if sa account is enabled
SELECT name, is_disabled FROM sys.sql_logins WHERE name = 'sa';

-- Enable sa account if needed
ALTER LOGIN sa ENABLE;
GO

-- Set password (replace with your password)
ALTER LOGIN sa WITH PASSWORD = 'Thinuka123';
GO
```

### 4. Test Connection
Test the connection string in your application.properties:

```properties
spring.datasource.url=jdbc:sqlserver://localhost:1433;databaseName=CarsellingDB;encrypt=false;trustServerCertificate=true;
spring.datasource.username=sa
spring.datasource.password=Thinuka123
spring.datasource.driver-class-name=com.microsoft.sqlserver.jdbc.SQLServerDriver
```

### 5. Run Database Scripts
Execute the SQL scripts in order:
1. `01_create_database.sql`
2. `02_create_tables.sql`
3. `03_insert_sample_data.sql`
4. `04_create_procedures.sql`

## Alternative Solutions

### Solution A: Use Windows Authentication
If you prefer Windows Authentication:

```properties
spring.datasource.url=jdbc:sqlserver://localhost:1433;databaseName=CarsellingDB;encrypt=false;trustServerCertificate=true;integratedSecurity=true;
spring.datasource.username=
spring.datasource.password=
# Remove the username and password for Windows Authentication
```

### Solution B: Create a New SQL User
```sql
-- Create new login
CREATE LOGIN carselling_app WITH PASSWORD = 'YourSecurePassword123!';

-- Create user in database
USE CarsellingDB;
CREATE USER carselling_app FOR LOGIN carselling_app;

-- Grant permissions
ALTER ROLE db_datareader ADD MEMBER carselling_app;
ALTER ROLE db_datawriter ADD MEMBER carselling_app;
```

Then update application.properties:
```properties
spring.datasource.username=carselling_app
spring.datasource.password=YourSecurePassword123!
```

### Solution C: Use Docker SQL Server
If you don't have SQL Server installed:

```bash
# Pull and run SQL Server in Docker
docker run -e "ACCEPT_EULA=Y" -e "SA_PASSWORD=Thinuka123" \
   -p 1433:1433 --name sql_server_demo \
   -d mcr.microsoft.com/mssql/server:2019-latest
```

## Troubleshooting Common Issues

### Issue 1: "TCP/IP is not enabled"
**Solution**: Enable TCP/IP in SQL Server Configuration Manager
1. Open "SQL Server Configuration Manager"
2. Go to "SQL Server Network Configuration" -> "Protocols for MSSQLSERVER"
3. Enable "TCP/IP"
4. Restart SQL Server service

### Issue 2: "Port 1433 is blocked"
**Solution**: Check firewall and port availability
```bash
# Check if port is open
Test-NetConnection -ComputerName localhost -Port 1433
```

### Issue 3: "Login failed for user 'sa'"
**Solution**: Enable sa account and set password
```sql
ALTER LOGIN sa ENABLE;
ALTER LOGIN sa WITH PASSWORD = 'YourPassword';
```

### Issue 4: "Database doesn't exist"
**Solution**: Create the database first
```sql
CREATE DATABASE CarsellingDB;
```

## Testing the Application

### 1. Start with H2 (Recommended for testing)
```bash
mvn spring-boot:run -Dspring-boot.run.profiles=h2
```

### 2. Access the application
- URL: `http://localhost:8080`
- H2 Console: `http://localhost:8080/h2-console`

### 3. Test SQL Server (after setup)
```bash
mvn spring-boot:run
```

## Recommended Approach

1. **First**: Test with H2 database to verify the application works
2. **Then**: Set up SQL Server following the steps above
3. **Finally**: Switch back to SQL Server configuration

## Application Properties for Different Environments

### For H2 Testing (application-h2.properties)
```properties
spring.profiles.active=h2
spring.datasource.url=jdbc:h2:mem:testdb
spring.datasource.username=sa
spring.datasource.password=
spring.datasource.driver-class-name=org.h2.Driver
spring.jpa.hibernate.ddl-auto=create-drop
```

### For SQL Server Production (application.properties)
```properties
spring.profiles.active=prod
spring.datasource.url=jdbc:sqlserver://localhost:1433;databaseName=CarsellingDB;encrypt=false;trustServerCertificate=true;
spring.datasource.username=sa
spring.datasource.password=Thinuka123
spring.datasource.driver-class-name=com.microsoft.sqlserver.jdbc.SQLServerDriver
spring.jpa.hibernate.ddl-auto=update
```

## Next Steps

1. Try running with H2 first to verify the application works
2. If H2 works, then set up SQL Server
3. Run the database scripts to create tables and sample data
4. Test the full application with SQL Server

If you still encounter issues, please share the specific error message from the console log.
