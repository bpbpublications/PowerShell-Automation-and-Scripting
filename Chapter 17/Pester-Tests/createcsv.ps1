$encoding = [System.Text.Encoding]::UTF8
$path = "C:\PowerShell Automation\export.csv"

$csvContent = "Name,Age`nAhmed,32"
Out-File -InputObject $csvContent -FilePath $path -Encoding $encoding



