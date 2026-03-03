
# Sample PowerShell commands to manage processes

# Lists all running processes
Get-Process -name notepad

# Lists detailed information about notepad process
Get-Process -name notepad -FileVersionInfo

# Lists all running processes with selected properties on out gridview
Get-Process | out-gridview

# Lists all running processes sorted by CPU usage in descending order
Get-Process | where-object {$_.CPU -gt 10} | sort-object CPU -Descending | Select-Object Name, ID, CPU



