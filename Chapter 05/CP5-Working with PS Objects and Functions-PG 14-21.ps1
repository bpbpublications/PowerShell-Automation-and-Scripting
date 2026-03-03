#Advanced features of functions

#adding validation

function Set-Environment {
    param (
        [ValidateSet("Dev", "Test", "Prod")]
        [string]$Environment
    )
    Write-Output "You selected: $Environment"
}

#This will work
Set-Environment -Environment "Dev"

#This will throw an error
Set-Environment -Environment "Custom"



#validationg input with regular expressions


function Set-Username {
    param (
        [ValidatePattern("^[a-zA-Z0-9_]{3,15}$")]
        [string]$UserName
    )
    Write-Output "Username '$UserName' is accepted."
}
	
Set-Username -UserName "admin_user"   # Valid
Set-Username -UserName "user@!"        # Invalid – will throw an error



#Validating input with validation script

function Set-Age {
    param (
        [ValidateScript({ $_ -ge 18 -and $_ -le 99 })]
        [int]$Age
    )
    Write-Output "Age '$Age' is accepted."
}
	
Set-Age -Age 25     # Valid
Set-Age -Age 12     # Invalid – will throw an error



#validating input with validate range

function Set-VolumeLevel {
    param (
        [ValidateRange(0, 100)]
        [int]$Level
    )
    Write-Output "Volume set to $Level%"
}
	
Set-VolumeLevel -Level 80   # Valid
Set-VolumeLevel -Level 120  # Invalid


#Validating input with validation length


function Set-Username {
    param (
        [ValidateLength(3, 12)]
        [string]$User
    )
    Write-Output "Username '$User' accepted."
}
	
Set-Username -User "Admin"    # Valid
Set-Username -User "A"        # Invalid




#Validating input with validation count


function Set-TrustedDevices {
    param (
        [ValidateCount(1, 3)]
        [string[]]$Devices
    )
    Write-Output "You set $($Devices.Count) trusted device(s)."
}
	
Set-TrustedDevices -Devices "Laptop", "Phone"                       # Valid
	
Set-TrustedDevices -Devices @()                                     # Invalid
	
Set-TrustedDevices -Devices "Laptop", "Phone", "Tablet", "Desktop"  # Invalid




#Turn a function into an advanced function

function Restart-MyService {
    
    [CmdletBinding(SupportsShouldProcess = $true,ConfirmImpact=’High’)]
    param (
        [Parameter(Mandatory)]
        [string]$ServiceName
    )
	if ($PSCmdlet.ShouldProcess("Service: $ServiceName", "Restart")) {

        Write-Verbose "Restarting $ServiceName..."
        Restart-Service -Name $ServiceName -Force

    }
}


#show detailed messages
Restart-MyService -ServiceName "Spooler" -Verbose

#handle errors
Restart-MyService -ServiceName "Spooler" -ErrorAction Stop

#run function without making changes
Restart-MyService -ServiceName "Spooler" -WhatIf




#use of parameter sets 


function Get-UserData {
    [CmdletBinding(DefaultParameterSetName = "ByName")]
    param (
        [Parameter(ParameterSetName = "ByName", Mandatory)]
        [string]$UserName,

        [Parameter(ParameterSetName = "ById", Mandatory)]
        [int]$UserId
    )

    if ($PSCmdlet.ParameterSetName -eq "ByName") {
        Write-Output "Getting user by name: $UserName"
    }
    elseif ($PSCmdlet.ParameterSetName -eq "ById") {
        Write-Output "Getting user by ID: $UserId"
    }
}
	
	
Get-UserData -UserName "ahmed"  # Getting user by name: ahmed
Get-UserData -UserId 101 # Getting user by ID: 101




#accepting pipeline input

function Get-UpperCase {
    param (
        [Parameter(ValueFromPipeline)]
        [string]$Text
    )
    process {
        $Text.ToUpper()
    }
}

"hello", "world" | Get-UpperCase


#handling multiple inputs

Restart-Services {

    param (
        [string[]]$ServiceNames
    )
    foreach ($name in $ServiceNames) {
        Restart-Service -Name $name -Force       
    }
}

Restart-Services -ServiceNames "Spooler", "wuauserv"
