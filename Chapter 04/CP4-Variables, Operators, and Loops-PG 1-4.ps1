$Number = 1

Get-Variable number

#Name: Number
#Value: 1

$string = "This is a String"

Get-Variable string

#Name: String
#Value: This is a String


$Services = Get-Service

$Today = (Get-Date).DateTime

Get-Variable Today

#Name: Today
#Value: Current date and time

#Clears the variable services
Clear-Variable services

#a other way to clear the variable
$Services = $null

#Remove the variable by using Remove-Variable

Remove-Variable variablename

#Remove the variable by using Remove-Item
Remove-Item -Path Variable:\variablename

#check if a variable exists
Get-Variable 


#automatic variables

#shows the PowerShell version
$PSVersionTable

#shows the last errors
$Error

#shows the current directory
$PWD


#preference variables

#shows the current error action preference
$ErrorActionPreference

#contros if verbose messages are shown or not
$VerbosePreference

#defines when confirmation prompts are shown
$ConfirmPreference


