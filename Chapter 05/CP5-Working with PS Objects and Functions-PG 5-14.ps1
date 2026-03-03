#PowerShell Pipeline example

# Retrieves the last 5 entries from the System event log
Get-EventLog -LogName System | Select-Object -First 5

# Lists all enabled local users and formats the output as a table
Get-LocalUser | Where-Object { $_.Enabled -eq $true } | Format-Table Name, LastLogon

# Lists all processes using more than 100MB of memory and exports the list to a CSV file
Get-Process | Where-Object { $_.WorkingSet -gt 100MB } | Export-Csv -Path "high-memory-processes.csv" -NoTypeInformation


#PowerShell Objects

	$file = Get-Item "C:\example.txt"
	$file.Name # Property
	$file.FullName # Property
	$file.Delete() # Method
	This $file is an object of type System.IO.FileInfo.

#Object properties and methods


	$file = Get-Item "C:\PowerShell Workspace Demo\File1.txt" 
	Get-Member -InputObject $file 

	# using a pipeline 
	$file | Get-Member


#accessing object values using dot notation

   	$user = Get-LocalUser -Name "Administrator"
	$user.Name
    $user.Enabled


#example usage of of PS Objects


	# Get all running processes with CPU usage over 100
	Get-Process | Where-Object { $_.CPU -gt 100 }
	 
	# List services that are currently stopped
	Get-Service | Where-Object { $_.Status -eq 'Stopped' }
	 
	# Show just the names and statuses of the top 5 services
	Get-Service | Select-Object -First 5 -Property Name, Status
	
	# Check for the existence of a specific file in a directory
	$fileList = Get-ChildItem -Path "C:\PowerShell Workspace Demo" 
	
	foreach ($item in $fileList) { 
		if ($item.Name -eq "File1.txt") { 
			Write-Host "Found File1.txt" 
		} 
	}



#Powershell custom objects

#creating a custom object

	$userObject = [PSCustomObject]@{
	    UserName  = "ahmed"
	    LoginTime = (Get-Date)
	    Status    = "Active"
	}
	
	# Accessing the properties
	$userObject.UserName   # ahmed
	$userObject.LoginTime  # current date and time
	$userObject.Status     # Active



#creating object with new-Object

$person = New-Object -TypeName PSObject
$person | Add-Member -MemberType NoteProperty -Name "FirstName" -Value "Ahmed"
$person | Add-Member -MemberType NoteProperty -Name "LastName"  -Value "Uzejnovic"
$person | Add-Member -MemberType NoteProperty -Name "Age"       -Value 30

#creating object with select-object

$object = "" | Select-Object FirstName, LastName, Age
$object.FirstName = "Ahmed"
$object.LastName  = "Uzejnovic"
$object.Age       = 30


#order objects

$data = [ordered]@{
	    Name  = "Service1"
    Status = "Running"
    Time   = Get-Date
}

 $object = [PSCustomObject]$data



 #adding properties to custom objects

$userObject | Add-Member -MemberType NoteProperty -Name "Email" -Value "ahmed@example.com"
	
# Now the object has a new Email property
$userObject.Email   # ahmed@example.com





#modifing properties of custom objects

$userObject.Status = "Inactive"

# Now the Status property is updated
$userObject.Status   # Inactive


# Create a custom object representing a task

$task = [PSCustomObject]@{
    Name    = "BackupJob"
    Status  = "Running"
    Message = "Backup started."
}

# Now we want to update the property based on some input
$propertyName = "Status"
$newValue = "Completed"

# Update the property dynamically
$task.PSObject.Properties[$propertyName].Value = $newValue

# Output the result
$task


#Removing properties from custom objects

# Remove the "Email" property
$userObject.PSObject.Properties.Remove("Email")

# Check the object again
$userObject


#Creating custom objects in loops

$users = @()
#sample data
$usersData = @(
    @{UserName = "user1"; Status = "Active" },
    @{UserName = "user2"; Status = "Inactive" },
    @{UserName = "user3"; Status = "Active" }
)

foreach ($user in $usersData) {
    $userObject = [PSCustomObject]@{
        UserName  = $user.UserName
        Status    = $user.Status
        LoginTime = (Get-Date)
    }
    $users += $userObject
}
$users | Format-List



#working with object properties

#get property name
Get-Service | Select-Object -Property Name

#get also the status property
Get-Service | Select-Object -Property Name, Status


#Filter result on a specific property


$serviceList = Get-Service 

foreach ($service in $serviceList) { 

    if ($service.Status -eq "Running") 
    { 
        $service 
    } 
}

#sort object by property

Get-Service | Sort-Object Name



#Format the Output 

Get-Service | Format-List Name, Status

Get-Service | Format-Table Name, Status


