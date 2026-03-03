
# Demonstrates local scope of variables in PowerShell

function Test-LocalScope {
    
    $localVar = "I exist only in this function"

    Write-Output $localVar
}

Test-LocalScope

Write-Output $localVar  # This will return nothing because $localVar is not accessible outside the function


# script scope example

$Script:MyScriptVar = "Only available in this script"

function Show-ScriptScope {
 
    Write-Output $Script:MyScriptVar

}

Show-ScriptScope

Write-Output "This Variable is $MyScriptVar"  # This will work because $MyScriptVar is defined in script scope


#Global Scope example

$Global:MyGlobalVar = "Accessible everywhere"

function Show-GlobalScope {

    Write-Output $Global:MyGlobalVar

}

Show-GlobalScope #accessible everywhere

Write-Output "This Variable is $MyGlobalVar"  # This will work because $MyGlobalVar is defined in global scope


