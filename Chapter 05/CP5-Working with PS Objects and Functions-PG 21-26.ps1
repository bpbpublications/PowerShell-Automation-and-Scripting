#Handling errors with try,catch,finally


#example catch block not working because of non terminating error

try {
    Get-Content "C:\MissingFile.txt"
}
catch {
    Write-Error "An error occurred. File not found."
}
finally {
    Write-Host "Finished running the script."
}


#added erroractio stop to turn into an terminating error

try {
	    Get-Content "C:\MissingFile.txt" -ErrorAction Stop
}
catch {
    Write-Error "Now the catch block runs because we used -ErrorAction Stop."
}



#log errormessages

try {
    Get-Content "C:\MissingFile.txt" -ErrorAction Stop
}
catch {
    Write-Error "Error on line $($_.InvocationInfo.ScriptLineNumber): $($_.Exception.Message)"
}






#Organizing functions into modules

#create a sample module

#create a new File name  PowerShell_Tools.psm1 
#add the following code into the file PowerShell_Tools.psm1

function Get-DiskInfo {
    Get-PSDrive -PSProvider FileSystem | Select-Object Name, Free, Used, @{Name = "UsedPercent"; Expression = { [math]::Round(($_.Used / ($_.Used + $_.Free)) * 100, 2) } }
}

Export-ModuleMember -Function Get-DiskInfo

#Create a File Named MainScript.ps1
#copy the code below into the MainScript.ps1

Import-Module "C:\PowerShell Automation\Powershell Objects.ps1\PowerShell_Tools.psm1"

Get-DiskInfo




#Add comments or help to explain functions

function Test-ServiceStatus {
    <#
.SYNOPSIS
    This function checks if a Windows service is currently running.
.DESCRIPTION
    It accepts the name of a service and checks if the service is in a 'Running' state. Useful for monitoring scripts or status checks.
.PARAMETER Name
    The name of the Windows service you want to check.
.EXAMPLE
    Test-ServiceStatus -Name "Spooler"
    This will check if the 'Spooler' service is running.
.OUTPUTS
    Boolean (True or False)
.NOTES
    Author: Ahmed Uzejnovic
    Created: 2025-03-30
#>
    param (
        [string]$Name
    )
    $service = Get-Service -Name $Name -ErrorAction SilentlyContinue
    if ($service -and $service.Status -eq 'Running') {

      return $true

    }

    return $false
}

Get-Help Test-ServiceStatus



