#Monitoring service status with PowerShell


$ServerName = "localhost"
$ServicesToCheck = @("Spooler", "W32Time", "WFDSConMgrSvc")  # Example services
$LogPath = "C:\Temp\ServiceCheck.log"


if (-not (Test-Path -Path (Split-Path $LogPath))) {
    New-Item -ItemType Directory -Path (Split-Path $LogPath) -Force | Out-Null
}

	foreach ($serviceName in $ServicesToCheck) {
	    try {
	        $service = Get-Service -Name $serviceName -ComputerName $ServerName -ErrorAction Stop
	
	        if ($service.Status -ne "Running") {
	            $message = "$(Get-Date -Format 'u') - Service '$serviceName' is $($service.Status)"
	            $message | Out-File -FilePath $LogPath -Append
	            Write-Host $message -ForegroundColor Yellow
	        }
	        else {
	            Write-Host "Service '$serviceName' is running."
	        }
	    }
	    catch {
	        $errorMessage = "$(Get-Date -Format 'u') - Could not check service '$serviceName': $($_.Exception.Message)"
	        $errorMessage | Out-File -FilePath $LogPath -Append
	        Write-Host $errorMessage -ForegroundColor Red
	    }
	}



#modify LAB Settings

$labSwitch = "vEthernet ($labName)"
#run on host
New-NetNat -Name "LabNAT_$labName" -InternalIPInterfaceAddressPrefix "192.168.82.0/24"


#create selfsigned certificate

New-SelfSignedCertificate -Subject "CN=Graph-Mailer" -CertStoreLocation Cert:\LocalMachine\My  # upload public key to app
$cert = Get-ChildItem Cert:\LocalMachine\My | Where-Object { $_.Subject -eq "CN=Graph-Mailer" }
Export-Certificate -Cert $cert -FilePath "C:\Graph-Mailer.cer" | Out-Null



#send mail with graph over app


$TenantId   = "<Your-Tenant-ID>"
$ClientId   = "<Your-Client-ID>"
$Thumbprint = "<Your-Certificate-Thumbprint>"
$FromUPN    = "<Your-From-Mail-Address>"

Install-Module Microsoft.Graph.Users.Actions 
Import-Module Microsoft.Graph.Users.Actions

Connect-MgGraph -TenantId $TenantId -ClientId $ClientId -CertificateThumbprint $Thumbprint -NoWelcome
	
	# Build and send the message
	$body = @{
	  Message = @{
	    Subject = "Test mail from PowerShell Graph Automation"
	    Body    = @{ ContentType = "HTML"; Content = "<p>Hello from Graph.</p>" }
	    ToRecipients = @(@{ EmailAddress = @{ Address = "<Your-To-Mail-Address>" } })
	  }
	  SaveToSentItems = $true
	}
	Send-MgUserMail -UserId $FromUPN -BodyParameter $body



#merge mailing into service monitoring script

$ServerName = "localhost"
$ServicesToCheck = @("Spooler", "W32Time", "WFDSConMgrSvc")
$LogPath = "C:\Temp\ServiceCheck.log"

# Graph Auth
$TenantId   = "<Your-Tenant-ID>"
$ClientId   = "<Your-Client-ID>"
$Thumbprint = "<Your-Certificate-Thumbprint>"
$FromUPN    = "<Your-From-Mail-Address>"     # Must be the sender mailbox
	$ToUPN      = "<Your-To-Mail-Address>"
	
	# Load Graph Module
	Import-Module Microsoft.Graph.Users.Actions
	
	# Connect to Graph
	Connect-MgGraph -TenantId $TenantId -ClientId $ClientId -CertificateThumbprint $Thumbprint -NoWelcome
	
	# Prepare Logging
	if (-not (Test-Path -Path (Split-Path $LogPath))) {
	    New-Item -ItemType Directory -Path (Split-Path $LogPath) -Force | Out-Null
	}
	
	# Collect failures
	$serviceIssues = @()
	
	foreach ($serviceName in $ServicesToCheck) {
	    try {
	        $service = Get-Service -Name $serviceName -ComputerName $ServerName -ErrorAction Stop
	
	        if ($service.Status -ne "Running") {
	            $message = "$(Get-Date -Format 'u') - Service '$serviceName' is $($service.Status)"
	            $message | Out-File -FilePath $LogPath -Append
	            Write-Host $message -ForegroundColor Yellow
	            $serviceIssues += $message
	        }
	        else {
	            Write-Host "Service '$serviceName' is running."
	        }
	    }
	    catch {
	        $errorMessage = "$(Get-Date -Format 'u') - Could not check service '$serviceName': $($_.Exception.Message)"
	        $errorMessage | Out-File -FilePath $LogPath -Append
	        Write-Host $errorMessage -ForegroundColor Red
	        $serviceIssues += $errorMessage
	    }
	}
	
	# Send Email if there are any issues
	if ($serviceIssues.Count -gt 0) {
	    $emailBody = "<p>The following service issues were detected on <b>$ServerName</b>:</p><ul>"
	    foreach ($issue in $serviceIssues) {
	        $emailBody += "<li>$issue</li>"
	    }
	    $emailBody += "</ul>"
	
	    $body = @{
	        Message = @{
	            Subject = "Service Alert from $ServerName"
	            Body = @{
	                ContentType = "HTML"
	                Content = $emailBody
	            }
	            ToRecipients = @(
	                @{ EmailAddress = @{ Address = $ToUPN } }
	            )
	        }
	        SaveToSentItems = $true
	    }
	
	    Send-MgUserMail -UserId $FromUPN -BodyParameter $body
	}






