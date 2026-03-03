#Create and Manage Organisational Units

$Server = 'DC1'

New-ADOrganizationalUnit -Name "IT" -Path "DC=powershelllab,DC=local" -Server $Server
New-ADOrganizationalUnit -Name "HR" -Path "DC=powershelllab,DC=local" -Server $Server


try{

#check if the OUs already exist before creating them
	if (-not (Get-ADOrganizationalUnit -Filter { Name -eq "IT" } -Server $Server -ErrorAction SilentlyContinue)) {
	    New-ADOrganizationalUnit -Name "IT" -Path "DC=powershelllab,DC=local"
	    Write-Host "Created OU 'IT'."
	}
	else {
	    Write-Host "OU 'IT' already exists." -ForegroundColor Yellow
	}
	if (-not (Get-ADOrganizationalUnit -Filter { Name -eq "HR" } -Server $Server -ErrorAction SilentlyContinue)) {
	    New-ADOrganizationalUnit -Name "HR" -Path "DC=powershelllab,DC=local"
	    Write-Host "Created OU 'HR'."
	}
	else{
	    Write-Host "OU 'HR' already exists." -ForegroundColor Yellow
	}
	
	}catch {
	    Write-Host "Error creating OUs: $($_.Exception.Message)" -ForegroundColor Red
	}



# Move users and computers into OUs quick

Get-ADUser -Filter {GivenName -like "Maximilian"} -SearchBase "DC=powershelllab,DC=local" | 
    Move-ADObject -TargetPath "OU=HR,DC=powershelllab,DC=local"



#Move Users with check if object exits -> right way

try{

$SearchPath = "OU=HR,DC=powershelllab,DC=local"
$DestinationPath = "OU=IT,DC=powershelllab,DC=local"

$checksearchOU = Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$($SearchPath)'" -SearchBase "DC=powershelllab,DC=local" -Server $Server
$checkDestinationOU = Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$($DestinationPath)'" -SearchBase "DC=powershelllab,DC=local" -Server $Server

if($checksearchOU) {
	    $usersmoved = Get-ADUser -Filter * -SearchBase $SearchPath | 
	        Move-ADObject -TargetPath $DestinationPath -Server $Server -PassThru 
	    if($usersmoved) {
	        Write-Host "All users in OU $($SearchPath) have been moved to the $($DestinationPath) OU." -ForegroundColor Green
	    }
	    else {
	        Write-Host "No users were found in OU $($SearchPath) to move." -ForegroundColor Yellow
	    }
	} else {
	    Write-Host "OU $($SearchPath) does not exist. No users were moved." -ForegroundColor Red
	}
	
	} catch {
	    Write-Host "Error moving users: $($_.Exception.Message)" -ForegroundColor Red
	}



#create groups, add users to them safely


$Server = 'DC1'
$GroupName = "IT-Team"
$GroupPath = "OU=IT,DC=powershelllab,DC=local"
$UsersToAdd = @("uzejnahm", "seidlmic", "huberpet")

# Get the group (or create it if missing)
$group = Get-ADGroup -Identity $GroupName -Server $Server -ErrorAction SilentlyContinue

if (-not $group) {
	    try {
	        $group = New-ADGroup -Name $GroupName `
	                             -GroupScope Global `
	                             -GroupCategory Security `
	                             -Path $GroupPath `
	                             -Server $Server `
	                             -PassThru `
	                             -ErrorAction Stop
	        Write-Host "Group '$GroupName' created successfully." -ForegroundColor Green
	    }
	    catch {
	        Write-Host "Failed to create group '$GroupName': $($_.Exception.Message)" -ForegroundColor Red
	        return
	    }
	}else {
	    Write-Host "Group '$GroupName' already exists."
	}
	
	# Get all users from AD in one call
	$existingUsers = Get-ADUser -Filter * -Server $Server | Group-Object SamAccountName -AsHashTable -AsString
	
	# Get current group members once
	$currentMembers = Get-ADGroupMember -Identity $GroupName -Server $Server
	$currentMemberNames = $currentMembers.SamAccountName
	
	# Go through each user and only add if not already member
	foreach ($userName in $UsersToAdd) {
	    if (-not $existingUsers.ContainsKey($userName)) {
	        Write-Host "User '$userName' does not exist. Skipping." -ForegroundColor Yellow
	        continue
	    }
	
	    if ($currentMemberNames -notcontains $userName) {
	        try {
	            Add-ADGroupMember -Identity $GroupName -Members $userName -Server $Server -ErrorAction Stop
	            Write-Host "User '$userName' added to group '$GroupName'." -ForegroundColor Green
	        }
	        catch {
	            Write-Host "Could not add '$userName' to group: $($_.Exception.Message)" -ForegroundColor Red
	        }
	    }
	    else {
	        Write-Host "User '$userName' is already in group '$GroupName'. Skipping." -ForegroundColor Cyan
	    }
	}



#Search and filter Active Directory objects

#find all users with the last name Seidl

Get-ADUser -Filter { Surname -eq "Seidl" } -Server DC1

#To find all disabled accounts

Get-ADUser -Filter { Enabled -eq $false } -Server DC1


#To get all users whose names start with mi

Get-ADUser -Filter { Name -like "mi*" } -Server DC1

#find Users where department is IT -> better performence

Get-ADUser -Filter { Department -eq "IT" } -Properties Department -Server DC1



#Update User properties

Set-ADUser -Identity "seidlmic" `
    -Department "IT" `
    -Title "Automation Specialist" `
    -OfficePhone "01234" `
    -Server DC1


#check if properties were updated successfully

Get-ADUser -Identity "seidlmic" -Properties Department, Title, OfficePhone -Server DC1

#Update all account where department is IT

Get-ADUser -Filter { Department -eq "IT" } -Server DC1 |
Set-ADUser -Department "IT Department"


#update non standard attributes with replace

Set-ADUser -Identity "seidlmic" -Replace @{
    employeeID = "123456"
    info = "Added by script"
}


#use add to add an attribute

Set-ADUser -Identity "seidlmic" -Add @{ proxyAddresses = "smtp:alias@domain.com" }


# Clear an ad attribute

Set-ADUser -Identity "seidlmic" -Clear "employeeID", "info"





