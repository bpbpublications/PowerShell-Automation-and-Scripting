#Automating software deployment with Intune and PowerShell

#connect to Microsoft Graph with certificate

$TenantId   = "<your-tenant-id>"
$ClientId   = "<your-app-id>"
$Thumbprint = "<your-cert-thumbprint>"

Connect-MgGraph -TenantId $TenantId -ClientId $ClientId -CertificateThumbprint $Thumbprint


#Install corporate management module

Install-Module Microsoft.Graph.Devices.CorporateManagement
Import-Module Microsoft.Graph.Devices.CorporateManagement



#search with restcall in the microsoft store


$appName = "Firefox"

$storeSearchUrl = "https://storeedgefd.dsx.mp.microsoft.com/v9.0/manifestSearch"

$body = @{
    Query = @{
        KeyWord   = $appName
        MatchType = "Substring"
    }
	} | ConvertTo-Json
	
	$Search = Invoke-RestMethod -Uri $storeSearchUrl -Method POST -ContentType 'application/json' -body $body
	
	$App = $Search.Data




#set intune app values


$appUrl = "https://storeedgefd.dsx.mp.microsoft.com/v9.0/packageManifests/$($App.PackageIdentifier)"  
$app = Invoke-RestMethod -Uri $appUrl -Method GET 
$appId = $app.Data.PackageIdentifier
$appInfo = $app.Data.Versions[-1].DefaultLocale
$appInstaller = $app.Data.Versions[-1].Installers[-1]
$base64image = [Convert]::ToBase64String([IO.File]::ReadAllBytes('C:\Temp\firefox.jpeg'))


#build request body and create the app in Intune

$Url = "https://graph.microsoft.com/beta/deviceAppManagement/mobileApps"

$Body = @{
    '@odata.type'         = "#microsoft.graph.winGetApp"
    description           = $appInfo.ShortDescription
    developer             = $appInfo.Publisher
    displayName           = $appInfo.packageName
    informationUrl        = $appInfo.PublisherSupportUrl
    installExperience     = @{
	        runAsAccount = $appInstaller.scope
	    }
	       largeIcon             = @{
	        "@odata.type"= "#microsoft.graph.mimeContent"
	        type = "String"
	        value = $base64image
	    }
	    isFeatured            = $false
	    packageIdentifier     = $appId
	    privacyInformationUrl = $appInfo.PrivacyUrl
	    publisher             = $appInfo.publisher
	    repositoryType        = "microsoftStore"
	    roleScopeTagIds       = @()
	} | ConvertTo-Json 
	
	
	$result = Invoke-MgGraphRequest -Method POST -Uri $url -Body $body -ContentType "application/json"



#create app assignment

$assignUrl = "https://graph.microsoft.com/beta/deviceAppManagement/mobileApps/$($result.Id)/assign"

$assignBody = 
@{
    mobileAppAssignments = @(
        @{
            "@odata.type" = "#microsoft.graph.mobileAppAssignment"
            target        = @{
                "@odata.type" = "#microsoft.graph.groupAssignmentTarget"
	                "groupId" = "b1e8d85d-a36e-4279-9f05-f0799dbbd496"
	            }
	            intent        = "Required"
	            settings      = @{
	                "@odata.type"       = "#microsoft.graph.winGetAppAssignmentSettings"
	                notifications       = "showAll"
	                installTimeSettings = $null
	                restartSettings     = $null
	            }
	        }
	    )
	} | ConvertTo-Json -Depth 8
	
	
	Invoke-MgGraphRequest -Method POST -Uri $assignUrl -Body $assignBody -ContentType "application/json"