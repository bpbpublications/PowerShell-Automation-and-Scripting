$TenantId   = "<Your-Tenant-ID>"
$ClientId   = "<Your-Client-ID>"
$Thumbprint = "<Your-Certificate-Thumbprint>"
$FromUPN    = "<Your-From-Mail-Address>"
$ToUPN      = "<Your-To-Mail-Address>"


Import-Module Microsoft.Graph.Users.Actions -ErrorAction Stop

	
	Connect-MgGraph -TenantId $TenantId -ClientId $ClientId -CertificateThumbprint $Thumbprint -NoWelcome
	
	
	$event = Get-WinEvent -FilterHashtable @{
	    LogName = 'Security'
	    Id = 4625
	} -MaxEvents 1
	
	if ($event) {
	
	    $cleanMessage = ($event.Message -replace "`r?`n", " ") -replace '\s+', ' '
	    $eventTime = $event.TimeCreated
	
	
	    $emailBody = @"
	<p><b>Security Alert - Failed Logon Detected</b></p>
	<p><b>Time:</b> $eventTime</p>
	<p><b>Details:</b> $cleanMessage</p>
"@
	
	 
	    $body = @{
	        Message = @{
	            Subject = "Security Alert: Failed Logon Detected"
	            Body = @{
	                ContentType = "HTML"
	                Content     = $emailBody
	            }
	            ToRecipients = @(
	                @{ EmailAddress = @{ Address = $ToUPN } }
	            )
	        }
	        SaveToSentItems = $true
	    }
	
	    Send-MgUserMail -UserId $FromUPN -BodyParameter $body
	}



#check event based trigger definition

$TaskName = "TestTriggerOnEvent"
$task = Get-ScheduledTask | Where-Object TaskName -eq “$TaskName” 
$trigger = $task.Triggers 




#use cim to create event based trigger


$class = cimclass MSFT_TaskEventTrigger root/Microsoft/Windows/TaskScheduler
$trigger = $class | New-CimInstance -ClientOnly


$trigger.Enabled = $true
$trigger.Subscription = @"
<QueryList><Query Id="0" Path="Security"><Select Path="Security">*[System[Provider[@Name='Microsoft-Windows-Security-Auditing'] and EventID=4625]]</Select></Query></QueryList>
"@





#define the action to be taken when the event is triggered and register scheduled task

$ActionParams = @{
    Execute  = 'C:\Windows\system32\WindowsPowerShell\v1.0\powershell.exe'
    Argument = '-NoProfile -File C:\Scripts\SendSecurityAlert.ps1'
}

$Action = New-ScheduledTaskAction @ActionParams
$Principal = New-ScheduledTaskPrincipal -UserId 'NT AUTHORITY\SYSTEM' -LogonType ServiceAccount
$Settings = New-ScheduledTaskSettingsSet

	$splat = @{
	    TaskName    = 'Monitor Failed Logon Events'
	    Description = 'Runs a script to send an email alert on failed logon events.'
	    TaskPath    = '\CustomTasks\'
	    Principal   = $Principal
	    Settings    = $Settings
	    Trigger     = $Trigger
	    Action      = $Action
	}
	
	Register-ScheduledTask @splat



