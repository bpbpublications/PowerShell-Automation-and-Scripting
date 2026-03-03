#Installing the SQLServer Module


#Installing from the PowerShell Gallery

Install-Module -Name SqlServer -Scope CurrentUser
Install-Module -Name SqlServer -Scope AllUsers


#Verifying the installation

Get-Module -ListAvailable -Name SqlServer


#Import the Module

Import-Module SqlServer
Get-Command -Module SqlServer


#Connecting to SQL Server using PowerShell Modules

#Basic connection and query

$serverInstance = "localhost\SQLEXPRESS"
$databaseName = "PowerShell_Test_DB"
$query = "SELECT * FROM PowerShell_SQL_Table"

Invoke-Sqlcmd -ServerInstance $serverInstance -Database $databaseName -Query $query -TrustServerCertificate 

#store the results in a variable
$results = Invoke-Sqlcmd -ServerInstance $serverInstance -Database $databaseName -Query $query -TrustServerCertificate 
$results | Format-Table



#Create a SQL login and database user on the SQL Server isntance

##Run the following SQL commands in your SQL Server instance to create a login and user
CREATE LOGIN powershell_user WITH PASSWORD = 'YourSecurePassword123!';
USE PowerShell_Test_DB;
CREATE USER powershell_user FOR LOGIN powershell_user;
ALTER ROLE db_datareader ADD MEMBER powershell_user;
ALTER ROLE db_datawriter ADD MEMBER powershell_user;
#############################################


#Connect from PowerShell using SQL login

$username = "powershell_user"
$password = "YourSecurePassword123!" | ConvertTo-SecureString -AsPlainText -Force
$credential = New-Object System.Management.Automation.PSCredential ($username, $password)

Invoke-Sqlcmd -ServerInstance $serverInstance -Database $databaseName -Query $query -Credential $credential -TrustServerCertificate



#Connecting to SQL Server without Modules

#In the following code, we see how to insert data into the database with the .net method

$sqlquery = "INSERT INTO PowerShell_SQL_Table (FirstName, LastName, Email, CreatedDate, Quantity)
VALUES ('Ahmed', 'Uzejnovic', 'ahmed@example.com', GETDATE(), 5);
INSERT INTO PowerShell_SQL_Table (FirstName, LastName, Email, CreatedDate, Quantity)
VALUES ('Michael', 'Seidl', 'michael@example.com', GETDATE(), 10);"

$connectionString = "Server=localhost\SQLEXPRESS;Database=PowerShell_Test_DB;User ID=powershell_user;Password=YourSecurePassword123!;TrustServerCertificate=True"
$connection = New-Object System.Data.SqlClient.SqlConnection $connectionString
$connection.Open()
$command = $connection.CreateCommand()
$command.CommandText = $sqlquery
$reader = $command.ExecuteReader()
$connection.Close()



#Basic SELECT example

$sqlQuery = @"
	SELECT *
	FROM PowerShell_SQL_Table
"@
$connectionString = "Server=localhost\SQLEXPRESS;Database=PowerShell_Test_DB;User ID=powershell_user;Password=YourSecurePassword123!;TrustServerCertificate=True"
$connection = New-Object System.Data.SqlClient.SqlConnection $connectionString
$connection.Open()
$command = $connection.CreateCommand()
$command.CommandText = $sqlQuery
$reader = $command.ExecuteReader()
$table = New-Object System.Data.DataTable
$table.Load($reader)
$connection.Close()
$tableobject = $table | select-object FirstName, LastName, Email, CreatedDate, Quantity



#selecting data and using windows authentication you only need to change the connection string and then run the same code as above
$connectionString = "Server=localhost\SQLEXPRESS;Database=PowerShell_Test_DB;Integrated Security=True;TrustServerCertificate=True"



#Update with PowerShell using the SqlServer Module

$serverInstance = "localhost\SQLEXPRESS"
$database = "PowerShell_Test_DB"
$query = "UPDATE PowerShell_SQL_Table SET Quantity = 25 WHERE FirstName = 'Ahmed' AND LastName = 'Uzejnovic'"

Invoke-Sqlcmd -ServerInstance $serverInstance -Database $database -Query $query -TrustServerCertificate


#check if the update was successful

$query = "SELECT FirstName, LastName, Quantity FROM PowerShell_SQL_Table"
Invoke-Sqlcmd -ServerInstance $serverInstance -Database $database -Query $query -TrustServerCertificate





#Using parameters with Native .NET


# Define SQL Server instance and database name  
$serverInstance = "localhost\SQLEXPRESS"  
$database = "PowerShell_Test_DB"  

# Build the connection string using integrated authentication  
$connectionString = "Server=$serverInstance;Database=$database;Integrated Security=True;TrustServerCertificate=True"  

# Define the values to be updated in the database  
$firstName = "Ahmed"  
$lastName = "Uzejnovic"  
$quantity = 50  

# Define the SQL query with parameter placeholders to prevent SQL injection  
$query = "UPDATE PowerShell_SQL_Table SET Quantity = @quantity WHERE FirstName = @firstName AND LastName = @lastName"  

# Create and open the SQL connection using the connection string  
$connection = New-Object System.Data.SqlClient.SqlConnection $connectionString  
$connection.Open()  

# Create a SQL command object to run the query  
$command = $connection.CreateCommand()  
$command.CommandText = $query  

# Add parameter for Quantity and assign its value  
# Using parameters ensures secure data handling and avoids SQL injection  
$param1 = $command.Parameters.Add("@quantity", [System.Data.SqlDbType]::Int)  
$param1.Value = $quantity  

# Add parameter for FirstName and assign its value  
$param2 = $command.Parameters.Add("@firstName", [System.Data.SqlDbType]::VarChar, 50)  
$param2.Value = $firstName  

# Add parameter for LastName and assign its value  
$param3 = $command.Parameters.Add("@lastName", [System.Data.SqlDbType]::VarChar, 50)  
$param3.Value = $lastName  

# ExecuteNonQuery() runs the prepared SQL command on the server  
# It is used for operations that do not return data (e.g., INSERT, UPDATE, DELETE)  
$command.ExecuteNonQuery()  

# Close the connection to release resources  
$connection.Close()





#Working with results using the SqlServer Module
#We will retrieve the data as a PowerShell Object, so it is easy to work with it. Refer to the following code

$serverInstance = "localhost\SQLEXPRESS"
$database = "PowerShell_Test_DB"
$query = "SELECT FirstName, LastName, Quantity FROM PowerShell_SQL_Table"

$results = Invoke-Sqlcmd -ServerInstance $serverInstance -Database $database -Query $query -TrustServerCertificate

$filtered = $results | Where-Object { $_.Quantity -gt 10 }

$filtered | Format-Table


#To select data using the .NET method, we can refer to the following code sample

$connectionString = "Server=localhost\SQLEXPRESS;Database=PowerShell_Test_DB;Integrated Security=True;TrustServerCertificate=True"
$query = "SELECT FirstName, LastName, Quantity FROM PowerShell_SQL_Table"

$connection = New-Object System.Data.SqlClient.SqlConnection $connectionString
$connection.Open()

$command = $connection.CreateCommand()
$command.CommandText = $query

$reader = $command.ExecuteReader()
$table = New-Object System.Data.DataTable
$table.Load($reader)

$connection.Close()

$table | Where-Object { $_.Quantity -gt 10 } | Format-Table

#convert the datatable object into an powershell object

$table | Select-Object *




#Try Catch for SQL queries

try {
    $connectionString = "Server=localhost\SQLEXPRESS;Database=PowerShell_Test_DB1;Integrated Security=True;TrustServerCertificate=True"
    $connection = New-Object System.Data.SqlClient.SqlConnection $connectionString
    $connection.Open()

    $command = $connection.CreateCommand()
    $command.CommandText = "SELECT * FROM PowerShell_SQL_Table"
    $reader = $command.ExecuteReader()

    $table = New-Object System.Data.DataTable
    $table.Load($reader)
}
catch {
    Write-Error "Database query failed: $_"
}
finally {
    if ($connection.State -eq 'Open') {
        $connection.Close()
    }
}



#Error handling with Invoke-Sqlcmd


try {
    $serverInstance = "localhost\SQLEXPRESS"
    $databaseName = "PowerShell_Test_DB"
    $query = "SELECT * FROM PowerShell_SQL_Table"

    Invoke-Sqlcmd -ServerInstance $serverInstance -Database $databaseName -Query $query -TrustServerCertificate -ErrorAction Stop
}
catch {
    Write-Error "SQL query failed: $_"
}
