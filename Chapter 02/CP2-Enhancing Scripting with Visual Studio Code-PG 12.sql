	-- Create the test database
	CREATE DATABASE PowerShell_Test_DB;
	GO
	-- Switch to the test database
	USE PowerShell_Test_DB;
	GO
	-- Create the table
	CREATE TABLE PowerShell_SQL_Table 
	(
	    ID INT IDENTITY(1,1) PRIMARY KEY,
	    FirstName VARCHAR(50) NOT NULL,
	    LastName VARCHAR(50) NOT NULL,
	    Email VARCHAR(100),
	    CreatedDate DATE,
	    ModifiedDate DATE,
	    Quantity INT
	)
	;
	;
