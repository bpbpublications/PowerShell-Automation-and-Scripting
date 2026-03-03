#Enabling and disabling accounts

# Disable an account
Disable-ADAccount -Identity samaccountname

# Enable an account
Enable-ADAccount -Identity samaccountname


# Disable an account with set-aduser
Set-ADUser -Identity samaccountname -Enabled $false

# Enable an account with set-aduser
Set-ADUser -Identity samaccountname -Enabled $true

#Resetting account password

Set-ADAccountPassword -Identity auzejnovic -NewPassword (ConvertTo-SecureString "NewP@ssword1995" -AsPlainText -Force)

#To force a password change at next logon, use the following command

Set-ADUser -Identity auzejnovic -ChangePasswordAtLogon $true


#account login settings

Unlock-ADAccount -Identity auzejnovic


#Updating user attributes

Set-ADUser -Identity auzejnovic -Title "IT Support Specialist"

Set-ADUser -Identity auzejnovic -Title "IT Support Specialist" -PassThru | Get-ADUser -Properties title

#The following example allows you to update a user property dynamically using variables:

$user = "auzejnovic"
$propertie = 'title'
$value = 'IT Support Specialist 1'
	
Set-ADUser -Identity $user -Replace @{$propertie = $value} -PassThru | Get-AdUser -Properties $propertie

#Updating multiple properties

Set-ADUser -Identity auzejnovic `
    -Department "IT" `
    -Office "HQ-Building1" `
    -TelephoneNumber "+43 123 456 789"

#The same can be achieved by using -replace and a hashtable, shown as follows

Set-ADUser -Identity $user -Replace @{
    title                      = "IT Support Specialist"
    department                 = "IT"
    physicalDeliveryOfficeName = "HQ-2nd Floor"
} -PassThru | Get-ADUser -Properties title, department, physicalDeliveryOfficeName



#Managing group membership

#Get all groups for a user

Get-ADUser -Identity auzejnovic -Properties MemberOf | Select-Object -ExpandProperty MemberOf

#To get readable names, each Distinguished Name (DN) can be passed through Get-ADGroup
(Get-ADUser -Identity auzejnovic -Properties MemberOf).MemberOf | ForEach-Object {
    Get-ADGroup $_ | Select-Object -ExpandProperty Name
}


#Get all members of a group

Get-ADGroupMember -Identity "automation1"

#The following command retrieves all members of a group, including the nested ones

Get-ADGroupMember -Identity "automation1" -Recursive | Select-Object -ExpandProperty name


#Add a User to a Group
Add-ADGroupMember -Identity "automation2" -Members "mseidl"

#add multiple users to a group

Add-ADGroupMember -Identity "automation2" -Members "mseidl", "auzejnovic"


#Remove a User from a Group

Remove-ADGroupMember -Identity "automation2" -Members "auzejnovic" -Confirm:$false



#Time-based group membership

#The AD forest functional level must be Windows Server 2016 or higher, which can be checked using the following command
(Get-ADForest).ForestMode

#The PAM feature must be enabled

Get-ADOptionalFeature -Filter "name -eq 'Privileged Access Management Feature'"


#To enable the feature, use the following code

Enable-ADOptionalFeature 'Privileged Access Management Feature' `
    -Scope ForestOrConfigurationSet `
    -Target demo.local



#Adding a user to a group temporarily

$User = "mseidl"
$Group = "TTLGroup"
$TTL = New-TimeSpan -Minutes 5

Add-ADGroupMember -Identity $Group -Members $User -MemberTimeToLive $TTL


#View time-limited memberships

Get-ADGroup $Group -Property member -ShowMemberTimeToLive



#Searching for users and computers

#Get a single user by Samaccountname
Get-ADUser -Identity "auzejnovic"

#Get a user with additional properties
Get-ADUser -Identity auzejnovic -Properties DisplayName, Title, Department

#To access these properties, you can use dot sourcing
$user = Get-ADUser -Identity auzejnovic -Properties Title
$user.Title # Result -> IT Support Specialist


#Search for users with a filter

#returns all ad users
Get-ADUser -Filter *

#search for users based on a specific attribute
Get-ADUser -Filter "Title -eq 'IT Support Specialist'" -Properties Title

# Using wildcards *
Get-ADUser -Filter "Name -like 'ahm*'"

#Searching in a specific OU
Get-ADUser -Filter * -SearchBase "OU=European,OU=TESTUSER,DC=demo,DC=local"



#Get-Computer accounts

#To retrieve all computer objects in the domain, use the following command

Get-ADComputer -Filter *

#To narrow down the search

Get-ADComputer -Filter "Name -like 'SE*'"


#get additional properties

Get-ADComputer -Filter * -Properties OperatingSystem, LastLogonDate


#Using LDAP filters
Get-ADUser -LDAPFilter "(&(objectClass=user)(title=IT*))"



#Working with organizational units

#Create a new organizational unit

New-ADOrganizationalUnit -Name "IT-Automation-Users" -Path "DC=demo,DC=local"


#Move an object to an OU

$user = Get-ADUser -Identity "auzejnovic"
Move-ADObject -Identity $user.DistinguishedName -TargetPath "OU=IT-Automation-Users,DC=demo,DC=local"



#Rename an organizational unit

Get-ADOrganizationalUnit -Filter "Name -eq 'IT-Automation-Users'" | Rename-ADObject -NewName "IT-Department"

#Delete an Organizational unit


#To check if the protection is enabled

Get-ADOrganizationalUnit -Identity "OU=oldou,DC=demo,DC=local" -Properties ProtectedFromAccidentalDeletion

#remove protection
Set-ADOrganizationalUnit -Identity "OU=oldou, DC=demo, DC=local" -ProtectedFromAccidentalDeletion $false

#To delete an empty OU
Remove-ADOrganizationalUnit -Identity "OU=oldou, DC=demo, DC=local" -confirm:$false

#To delete a OU with other objects
Remove-ADOrganizationalUnit -Identity "OU=oldou, DC=demo, DC=local" -Recursive -Confirm:$false
