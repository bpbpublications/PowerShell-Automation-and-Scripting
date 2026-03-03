#Windows Task Scheduler for local automation

#run a powershell script

powershell.exe -ExecutionPolicy Bypass -File "C:\PowerShell Automation\Script.ps1"

#Create, edit, and manage tasks with PowerShell

$action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-ExecutionPolicy Bypass -File C:\PowerShell Automation\scheduledscript.ps1"
$trigger = New-ScheduledTaskTrigger -Daily -At 7am
$principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount
Register-ScheduledTask -TaskName "CreateFile" -Action $action -Trigger $trigger -Principal $principal

#remove task
Unregister-ScheduledTask -TaskName "CreateFile" -Confirm:$false

#List all tasks on the system

Get-ScheduledTask
