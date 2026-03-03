#Managing users in Entra ID

#We will use the delegated scenario

Connect-MgGraph -Scopes "User.ReadWrite.All"

#Getting a list of users

Get-MgUser #-> The list will only show the first 100 users 

#Show all Users 

Get-MgUser -All


#Viewing more user properties

Get-MgUser -Property JobTitle, MobilePhone, Department


#Filtering users

Get-MgUser -Filter "startsWith(displayName,'Oliver')"

Get-MgUser -Filter "department eq 'IT Department'"

Get-MgUser -Filter "accountEnabled eq true"

Get-MgUser -Filter "accountEnabled eq false"


#Creating new users in Entra ID

New-MgUser -AccountEnabled `
    -DisplayName "Max Mustermann" `
    -UserPrincipalName "max.mustermann@8knn7n.onmicrosoft.com" `
    -MailNickname "max.mustermann" `
    -PasswordProfile @{ Password = "P@ssword1234"; ForceChangePasswordNextSignIn = $true }


#Updating existing users in Entra ID

Update-MgUser -UserId "max.mustermann@8knn7n.onmicrosoft.com" -JobTitle "IT Administrator"

#check if the update was successful

Get-MGUser -Userid "max.mustermann@8knn7n.onmicrosoft.com" | Select-Object displayname, JobTitle


#Updating multiple properties at once

Update-MgUser -UserId "max.mustermann@8knn7n.onmicrosoft.com" `
    -Department "IT Department" `
    -MobilePhone "+43123456789" `
    -OfficeLocation "Building A - Room 102"

#verify the changes

Get-MGUser -Userid "max.mustermann@8knn7n.onmicrosoft.com" -Property  displayname, JobTitle, Department, MobilePhone, OfficeLocation | Select-Object displayname, JobTitle, Department, MobilePhone, OfficeLocation

#Disabling or enabling a user account

Update-MgUser -UserId "max.mustermann@8knn7n.onmicrosoft.com" -BodyParameter @{
    AccountEnabled = $false
}

#Delete a user

Remove-MgUser -UserId "max.mustermann@8knn7n.onmicrosoft.com"


#Restoring deleted users in Entra ID

Get-MgDirectoryDeletedItemAsUser

Restore-MgDirectoryDeletedItem -DirectoryObjectId ec1125f9-50d1-461d-927e-d7d557263217



#Managing groups in Entra ID

#Listing all groups

Get-MgGroup


#Filtering groups by name

Get-MgGroup -Filter "startsWith(displayName,'My Sample')"

Get-MgGroup -Filter "displayName eq 'My Sample Team 2'"

#Selecting specific group properties

Get-MgGroup -Property DisplayName, MailEnabled, SecurityEnabled | select DisplayName, MailEnabled, SecurityEnabled


#Creating a basic security group

New-MgGroup -DisplayName "IT Admins" `
            -MailEnabled:$false `
            -MailNickname "itadmins" `
            -SecurityEnabled `
            -GroupTypes @()


#Creating a Microsoft 365 unified group

New-MgGroup -DisplayName "Marketing Team" `
            -MailEnabled:$true `
            -MailNickname "marketingteam" `
            -SecurityEnabled:$false `
            -GroupTypes @("Unified")

#check if the group creation was successfull

Get-MgGroup -Filter "displayName eq 'Marketing Team'" -Property displayName,GroupTypes, SecurityEnabled | select DisplayName, GroupTypes, SecurityEnabled



#Deleting groups in Entra ID

#Deleting a security group

# First, retrieve the group to confirm you are targeting the correct one  
$Group = Get-MgGroup -Filter "displayName eq 'IT Admins'"  

# Review the group details before removing it  
$Group | Select-Object Id, DisplayName, Description  

# Use the retrieved group ID to safely remove the correct group  
Remove-MgGroup -GroupId $Group.Id



#Managing group memberships in Entra ID

#Adding members to a group

$Groupid = (Get-MgGroup -Filter "displayName eq 'My Sample Team 2'").ID
$Userid = (Get-MGUser -Filter "startsWith(displayName,'Oliver Adams')").ID

New-MgGroupMember -GroupId $Groupid -DirectoryObjectId $Userid


#Removing members from a group

$Groupid = (Get-MgGroup -Filter "displayName eq 'My Sample Team 2'").ID
$Userid = (Get-MGUser -Filter "startsWith(displayName,'Oliver Adams')").ID

Remove-MgGroupMemberByRef -GroupId $Groupid -DirectoryObjectId $Userid


#Listing members from a group

Get-MgGroupMember -GroupId $Groupid | Select-Object id,AdditionalProperties


#Managing applications and service principals

#Listing all applications

Get-MgApplication

#Viewing service principals

Get-MgServicePrincipal


#Creating a new application in Entra ID

$app = New-MgApplication -DisplayName "Automation Script App" -SignInAudience "AzureADMyOrg"

#Creating a service principal for the application
New-MgServicePrincipal -AppId " a3b5031e-7629-44ec-a603-627af6384375"

#verifying the creation
Get-MgServicePrincipal -Filter "appid eq 'a3b5031e-7629-44ec-a603-627af6384375'"


#Removing applications and service principals

#Removing an application registration

Remove-MgApplication -ApplicationId "9b0a50cf-6b83-42ed-9b05-66f44045e535"

#Remove the service principal

Remove-MgServicePrincipal -ServicePrincipalId "46a19643-2499-4e08-95fa-b53597e74847"



#Managing roles and access in Entra ID

#Viewing available directory roles

Get-MgDirectoryRole


#List members of a specific role

Get-MgDirectoryRoleMember -DirectoryRoleId "ca7c54ca-6fd2-4b70-9a96-174a86d7a66d"


#Assigning a role to a user

$rolename = "Global Reader"
$userPrincipalName = "max.mustermann@8knn7n.onmicrosoft.com"

$userid = (Get-MgUser -Filter "userPrincipalName eq '$($userPrincipalName)'").id
$Roleid = (Get-MgDirectoryRole -Filter "displayName eq '$($rolename)'").id

New-MgDirectoryRoleMemberByRef -DirectoryRoleId $Roleid -BodyParameter @{
    "@odata.id" = "https://graph.microsoft.com/v1.0/directoryObjects/$($userid)"
}



#Removing a role assignment

$rolename = "Global Reader"
$userPrincipalName = "max.mustermann@8knn7n.onmicrosoft.com"

$userid = (Get-MgUser -Filter "userPrincipalName eq '$($userPrincipalName)'").id
$Roleid = (Get-MgDirectoryRole -Filter "displayName eq '$($rolename)'").id
