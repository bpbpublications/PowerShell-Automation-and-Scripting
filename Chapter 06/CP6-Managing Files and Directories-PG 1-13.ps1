#Creating files and folders

New-Item -Path "C:\PowerShell Automation\log.txt" -ItemType File


New-Item -Path "C:\PowerShell Automation\Logs" -ItemType Directory


New-Item -Path "C:\PowerShell Automation\Logs\script.ps1" -ItemType File


#check if folder exists, if not create it
if (-not (Test-Path -Path "C:\PowerShell Automation\Logs")) {
    New-Item -Path "C:\PowerShell Automation\Logs" -ItemType Directory
}

#using -force

New-Item -Path "C:\PowerShell Automation\log.txt" -ItemType File -Force


#check if path exists with path in variable and create it if not existing

$logFolder = "C:\PowerShell Automation\Logs"
if (-not (Test-Path $logFolder)) {
    New-Item -Path $logFolder -ItemType Directory
}


#write content with set-content

$logFolder = "C:\PowerShell Automation\Logs"
Set-Content -Path "$logFolder\DailyReport.txt" -Value "Task completed successfully."


#appending text

Add-Content -Path "$logFolder\DailyReport.txt" -Value "Finished step 2 at $(Get-Date)"


#Saving command output to files

Get-Process | Out-File -FilePath "$logFolder\RunningProcesses.txt"


#Replacing text in files


@"
[General]
AppName=PowerScript
Version=1.0
EnableLogging=true

[User]
username=olduser
Language=en-US
Theme=Dark
"@ | Set-Content -Path "$logFolder\Settings.ini" -force

$content = Get-Content -Path "$logFolder\Settings.ini"
$content = $content -replace "username=olduser", "username=newuser"
Set-Content -Path "$logFolder\Settings.ini" -Value $content



#Copy-Item versus Move-Item

#copy item -> original item stays where it is
Copy-Item -Path "$logFolder\DailyReport.txt" -Destination "$logFolder\Destination"

#original item moves to the new location.
Move-Item -Path "$logFolder\RunningProcesses.txt" -Destination "$logFolder\Destination"


#Copying files and folders with all contents

Copy-Item -Path "C:\PowerShell Automation" -Destination "C:\PowerShell Automation Backup" -Recurse


#Using wildcards to filter files

Copy-Item -Path "$logFolder\*.txt" -Destination "$logFolder\Destination"

Move-Item -Path "$logFolder\error*.log" -Destination "$logFolder\Destination"


#Moving items across drives or networks

Move-Item -Path "$logFolder\source\DailyReport.txt" -Destination "\\WINDEV2407EVAL\Fileshare"


#Renaming files and folders

Rename-Item -Path "$logFolder\oldname.txt" -NewName "newname.txt"

Rename-Item -Path "$logFolder\Destination" -NewName "Renamed_Destination"


#Deleting items with Remove-Item

Remove-Item -Path "$logFolder\Renamed_Destination\Summary.txt"

Remove-Item -Path "$logFolder\Renamed_Destination"

Remove-Item -Path "$logFolder\Renamed_Destination" -Force



#Managing file attributes

#view file attributes
[System.Io.FileAttributes] | Get-Member -Static -MemberType property


#Viewing attributes using .Attributes
(Get-Item -Path "$logFolder\script.ps1").Attributes


#Changing and removing attributes
(Get-Item -Path "$logFolder\script.ps1").Attributes = "ReadOnly"

#Another way to remove or reset the attributes 
(Get-Item -Path "$logFolder\script.ps1" -Force).Attributes = ""

#The following code will set the attribute to hidden
(Get-Item -Path "$logFolder\script.ps1").Attributes += "Hidden"

#to get hidden file with get-item -force is used
(Get-Item -Path "$logFolder\script.ps1" -Force).Attributes

