
#functions in PowerShell


#crate and call a function

function Hello-PowerShell {
	    Write-Output "Hello from PowerShell!"
}

Hello-PowerShell



#reusing logic instead of repetition
function Print-Message {
        Write-Output "Everything is running smoothly."
    }
	
# Call the function

Print-Message




#function with parameters

function Greet-User {
	param (
	    [string]$Name
	)

	Write-Output "Hello, $Name!"
	
}
	
Greet-User -Name "Ahmed"


#function with multiple parameters
function Test-Function ($param1, $param2) {
	Write-Output "Param1: $param1"
	Write-Output "Param2: $param2"
	}
	
Test-Function "One" "Two"


#setting default parameter values

function Greet-User {
	param (
    
    [string]$Name = "Guest"
	
    )

    Write-Output "Hello, $Name!"

}


#returning values from functions

function Get-UserInfo {
    
    return [PSCustomObject]@{
    
        UserName = "ahmed"
        Role     = "Admin"
    }
}




function Write-Log {
    param (
        [string]$Message,
        [string]$Type = "Info"
    )

    return [PSCustomObject]@{
        TimeStamp = Get-Date
        Type      = $Type
        Message   = $Message
    }
}   

$logEntry = Write-Log -Message "Script started"
$logEntry

