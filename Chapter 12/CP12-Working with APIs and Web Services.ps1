#Basics of REST APIs and HTTP methods

https://api.company.com/users

https://graph.microsoft.com/v1.0/me



#Using PowerShell to call APIs

Invoke-RestMethod -Uri "https://official-joke-api.appspot.com/random_joke"

#You can also save the result into a variable and access the returned values, shown as follows

$response = Invoke-RestMethod -Uri "https://official-joke-api.appspot.com/random_joke"

$response.setup   #-> What did the Dorito farmer say to the other Dorito farmer?
$response.punchline #-> Cool Ranch!

<#
If you want to send data, for example, to create a new user, you can do it as shown in the following example
#>

$uri     = "https://api.example.com/users"
$headers = @{
    Authorization = "Bearer eyJxyz..."
    Accept        = "application/json"
}
$body = @{
    name  = "Ahmed"
    email = "ahmed@example.com"
} | ConvertTo-Json

$apiParams = @{
    Uri         = $uri
    Method      = "Post"
    Headers     = $headers
    Body        = $body
    ContentType = "application/json"
}

Invoke-RestMethod @apiParams


# convert Json Data to PowerShell Object

$json = Get-Content -Path ".\data.json" -Raw
$data = $json | ConvertFrom-Json


#api keys

$headers = @{
    "x-api-key" = "1234567890abcdef"
}

Invoke-RestMethod -Uri "https://api.example.com/data" -Headers $headers

#It is also possible to add the api-key directly into the query, shown as follows:

$uri = "https://api.example.com/data?apikey=1234567890abcdef"
Invoke-RestMethod -Uri $uri


#Bearer tokens

$headers = @{
    "Authorization" = "Bearer eyJ0eXAiOiJKV1QiLCJhbGci..."
}

Invoke-RestMethod -Uri "https://graph.microsoft.com/v1.0/me" -Headers $headers


#Store a token when working with PowerShell

#https://learn.microsoft.com/de-de/powershell/module/microsoft.powershell.secretmanagement/?view=ps-modules

# run only if modules are not installed
# Install-Module Microsoft.PowerShell.SecretManagement -Scope CurrentUser
# Install-Module Microsoft.PowerShell.SecretStore       -Scope CurrentUser

Import-Module Microsoft.PowerShell.SecretManagement
Import-Module Microsoft.PowerShell.SecretStore

# Register vault
if (-not (Get-SecretVault -Name "PowerShellVault" -ErrorAction SilentlyContinue)) {
    Register-SecretVault -Name "PowerShellVault" -ModuleName Microsoft.PowerShell.SecretStore -DefaultVault
}

#Unlock the Secret Store
Unlock-SecretStore

# Save the token in the vault
Set-Secret -Name "ApiToken" -Secret "eyJ0eXAiOiJKV1QiLCJhbGci" -Vault "PowerShellVault"

# List available secrets
Get-SecretInfo

# Read the token back as plain text
$token = Get-Secret -Name "ApiToken" -Vault "PowerShellVault" -AsPlainText


#https://learn.microsoft.com/en-us/powershell/utility-modules/secretmanagement/how-to/using-azure-keyvault?view=ps-modules




#Examples of calling Microsoft Graph API

$ApplicationClientId     = 'clientid'        # Application (Client) ID
$ApplicationClientSecret = 'client secret'   # Application Secret Value
$TenantId                = 'tenantid'        # Directory (Tenant) ID

$TokenUrl = "https://login.microsoftonline.com/$TenantId/oauth2/v2.0/token"

$Body = @{
    grant_type    = 'client_credentials'
    client_id     = $ApplicationClientId
    client_secret = $ApplicationClientSecret
    scope         = 'https://graph.microsoft.com/.default'
}

$Response = Invoke-RestMethod -Method Post -Uri $TokenUrl -Body $Body -ContentType 'application/x-www-form-urlencoded'
$AccessToken = $Response.access_token


#header  for further requests

$headers = @{ Authorization = "Bearer $AccessToken" }



#Get all Entra ID users

$uri = "https://graph.microsoft.com/v1.0/users"
$response = Invoke-RestMethod -Uri $uri -Headers $headers
$response.value

#Get a specific user

$upn = "ahmed@contoso.com"
$uri = "https://graph.microsoft.com/v1.0/users/$upn"
$response = Invoke-RestMethod -Uri $uri -Headers $headers

$response.displayName
$response.jobTitle
$response.department




#Get user group memberships


$uri = "https://graph.microsoft.com/v1.0/users/$upn/memberOf"
$response = Invoke-RestMethod -Uri $uri -Headers $headers
foreach ($group in $response.value) {
    $group.displayName
    $group.id
}


#Create a new user

$uri = "https://graph.microsoft.com/v1.0/users"
$body = @{
    accountEnabled    = $true
    displayName       = "Test User"
    mailNickname      = "testuser"
    userPrincipalName = "testuser@yourtenant.onmicrosoft.com"
    passwordProfile   = @{
        forceChangePasswordNextSignIn = $true
        password = "SecurePassword123!"
    }
} | ConvertTo-Json -Depth 3

Invoke-RestMethod -Uri $uri -Headers $headers -Method Post -Body $body -ContentType "application/json"



#Handle pagination

$uri = "https://graph.microsoft.com/v1.0/users"
$users = @()
do {
    $response = Invoke-RestMethod -Uri $uri -Headers $headers

    # Go through each item in the current page
    foreach ($user in $response.value) {
        $users += $user.displayName
    }

    # Get the link to the next page (if there is one)
    $uri = $response.'@odata.nextLink'
} while ($uri)

$users.count # result -> 799


#Set page size with top

$uri = "https://graph.microsoft.com/v1.0/users?`$top=50"
$response = Invoke-RestMethod -Uri $uri -Headers $headers

$response.value.count # result -> 50


<#
Let us say you want to get all users whose display name starts with the letter A. You might try this:
#>

# This looks fine at first, but it will fail
$uri = "https://graph.microsoft.com/v1.0/users?$filter=startswith(displayName,'A')"
$response = Invoke-RestMethod -Uri $uri -Headers $headers

<#
The preceding code looks correct, but because $filter is not escaped, 
PowerShell tries to find a variable named filter. 
If that variable does not exist, the $filter part disappears from the URL completely, or worse, 
it gets replaced with an empty string or the wrong value. 
That means the response would contain all users or the first 100 users if paging is not used.
#>

#The correct version looks almost the same but has a backtick before the $:

# This version works
$uri = "https://graph.microsoft.com/v1.0/users?`$filter=startswith(displayName,'A')"
$response = Invoke-RestMethod -Uri $uri -Headers $headers



#Sending a simple GET request

$response = Invoke-RestMethod -Uri 'https://jsonplaceholder.typicode.com/posts' -Method GET
$response | Format-Table id, title

#Processing the response
foreach ($post in $response) {
    Write-Host "Title: $($post.title)"
}


#Sending a POST request with data

$postData = @{
    userId = 1
    title  = "My first blog post from PowerShell"
    body   = "This post was sent using Invoke-RestMethod."
} | ConvertTo-Json

$response = Invoke-RestMethod -Uri 'https://jsonplaceholder.typicode.com/posts' -Method POST -Body $postData -ContentType 'application/json'

$response



#Updating data with a PUT request

$updateData = @{
    userId = 1
    id     = 1
    title  = "Updated title via PowerShell"
    body   = "Updated content using a PUT request"
} | ConvertTo-Json

$response = Invoke-RestMethod -Uri 'https://jsonplaceholder.typicode.com/posts/1' -Method PUT -Body $updateData -ContentType 'application/json'
$response

#Deleting data with a DELETE request

Invoke-RestMethod -Uri 'https://jsonplaceholder.typicode.com/posts/1' -Method DELETE


#Working with status codes and error handling

$response = Invoke-WebRequest -Uri 'https://jsonplaceholder.typicode.com/posts/1' -Method GET
$response.StatusCode

#add catch block when error happens

try {
    $response = Invoke-RestMethod -Uri 'https://jsonplaceholder.typicode.com/posts/invalid' -ErrorAction Stop
    $response
} catch {
    Write-Host "Request failed: $($_.Exception.Message)"
}



#Invoke-RestMethod versus Invoke-WebRequest

$response = Invoke-WebRequest -Uri 'https://jsonplaceholder.typicode.com/posts/1'
$data = $response.Content | ConvertFrom-Json
$data.title



#Handling errors and logging API responses

#Using try and catch

try {
    $response = Invoke-RestMethod -Uri $uri -Method Get -ErrorAction Stop
    Write-Host "Request successful"
    $response
} catch {
    Write-Host "Request failed"
    Write-Host $_.Exception.Message
    Add-Content -Path "C:\Temp\errorlog.log" -Value ("[$(Get-Date)] $_")
}


#Handling status code errors

try {
    $response = Invoke-WebRequest -Uri $uri -Method Get -ErrorAction Stop
    if ($response.StatusCode -eq 200) {
        Write-Host "Request was successful"
    } else {
        Write-Host "Unexpected status code: $($response.StatusCode)"
    }
} catch {
    Write-Host "API call failed: $($_.Exception.Message)"
}



#Logging with a function or logging module


function Write-Log {
    param (
        [string]$Message,
        [string]$Level = "INFO"
    )
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Add-Content -Path "C:\Temp\log.txt" -Value "[$timestamp] [$Level] $Message"
}

Write-Log -Message "API call started"
Write-Log -Message "API call failed" -Level "ERROR"


#Logging the full response

$response | ConvertTo-Json -Depth 5 | Out-File -FilePath "c:\temp\apidata.json" -Encoding utf8


#bp

#	Keep JSON structures readable

$body = @{
    name  = "New user"
    email = "user@example.com"
    role  = "admin"
} | ConvertTo-Json


#	Validate responses before processing

if ($response -and $response.name) {
    Write-Host "User found: $($response.name)"
} else {
    Write-Host "No user found or response was empty"
}


#	Keep scripts modular

function Get-WeatherData {
    param ($city)
    $uri = "https://api.weather.com/data/$city"
    $result = Invoke-RestMethod -Uri $uri -Method Get
    return $result
}


#	Use -Depth with ConvertTo-Json

$body | ConvertTo-Json -Depth 5

