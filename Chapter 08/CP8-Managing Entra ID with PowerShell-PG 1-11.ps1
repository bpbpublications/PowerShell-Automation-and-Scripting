
#Entra ID Management with PowerShell

#graph url 

https://graph.microsoft.com

#example to get a list of users
#Do not try this right now. This code is only an example to show you what the code looks like

$uri = "https://graph.microsoft.com/v1.0/users"
$headers = @{
    Authorization = "Bearer eyJ0eXAiOiJKV..."  # Access token
}
Invoke-RestMethod -Uri $uri -Headers $headers -Method GET

#example to get a user with mg graph module
#this is also just an example do not run this code right now
Get-MGUser 




#Installing the MG Graph module

#This will download and install all parts of Microsoft Graph for your user account. The installation might take a few minutes.
Install-Module Microsoft.Graph -Scope CurrentUser

#If you only need a small part of Microsoft Graph, like managing users, you can install specific parts instead. For example, the Microsoft.Graph.Users permission scope is as follows

Install-Module Microsoft.Graph.Users -Scope CurrentUser


#Connect to Microsoft Graph

Connect-MgGraph

Get-MgContext


#Connect to Graph with Permission Scopes

Connect-MgGraph -Scopes "User.Read.All,Group.ReadWrite.All,Device.Read.All,Directory.Read.All"


#Unattended connection with application permissions

#To connect to Microsoft Graph, we need the following sample code, in which we must update the ClientID, client secret, and the tenantid with the values of the application.

# Define the Application (Client) ID and Secret
$ApplicationClientId = 'clientid' # Application (Client) ID
$ApplicationClientSecret = 'client secret' # Application Secret Value
$TenantId = 'tenantid' # Tenant ID

# Convert the Client Secret to a Secure String
$SecureClientSecret = ConvertTo-SecureString -String $ApplicationClientSecret -AsPlainText -Force

# Create a PSCredential Object Using the Client ID and Secure Client Secret
$ClientSecretCredential = New-Object -TypeName System.Management.Automation.PSCredential -ArgumentList $ApplicationClientId, $SecureClientSecret
# Connect to Microsoft Graph Using the Tenant ID and Client Secret Credential
Connect-MgGraph -TenantId $TenantId -ClientSecretCredential $ClientSecretCredential
