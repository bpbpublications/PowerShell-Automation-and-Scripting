#Advanced file operations with .NET

#Working with [System.IO]

$file = New-Object System.IO.FileInfo "$logFolder\script.ps1"
$file.Name
$file.Length
$file.CreationTime
$file.Extension


#Reading and writing files using file streams

$filecontent = [System.IO.File]::ReadAllText("C:\PowerShell Automation\Logs\Settings.ini")

#write this text to another file
[System.IO.File]::WriteAllText("C:\PowerShell Automation\Logs\PSFile.txt", "This text was added by .NET-powered file writing `n $filecontent.")


# CMDLET	        .NET
# Get-Content  ->	[System.IO.File]::ReadAllText()
# Set-Content  ->	[System.IO.File]::WriteAllText()
# Add-Content  ->	[System.IO.File]::AppendAllText()
# Copy-Item    ->	[System.IO.File]::Copy()
# Remove-Item  ->	[System.IO.File]::Delete()
