
#Installing RSAT Tools on windows 10 and Windows 11

Add-WindowsCapability -Online -Name "Rsat.ActiveDirectory.DS-LDS.Tools~~~~0.0.1.0"

#Installing on Windows Server

Install-WindowsFeature -Name "RSAT-AD-PowerShell"

#Import Module after successfull installation

Import-Module ActiveDirectory 

#Get Module

Get-Module -Name ActiveDirectory


#Get Command

Get-Command -Module ActiveDirectory


#Creating and managing user accounts

$credentials = Get-Credential -UserName "user" -Message "Enter your password"	
Get-ADuser -Identity "ahmed" -Server "DC01" -Credential $credentials


#create a new User in a specific OU

$firstName = "automation" 
$lastName = "test"
$samAccountName = "atest"
$userPrincipalName = "$firstName$lastName@demo.local"
$displayName = "$firstName $lastName"
$ouPath = "OU=European,OU=TESTUSER,DC=demo,DC=local"
$password = ConvertTo-SecureString "P@ssword123" -AsPlainText -Force

$userParams = @{
    Name              = $displayName
    GivenName         = $firstName
    Surname           = $lastName
    SamAccountName    = $samAccountName
    UserPrincipalName = $userPrincipalName
    DisplayName       = $displayName
    Path              = $ouPath
    AccountPassword   = $password
    Enabled           = $true
}

New-ADUser @userParams

#To receive output after creating a user and to store the created user object for further use in the script
$user = New-ADUser @userParams -PassThru


