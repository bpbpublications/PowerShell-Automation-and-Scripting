#Advanced Debugging and Error Handling

#Common error handling practices

$Error

$Error[0]

$Error[0] | select *


#these error details are accessible to get some more information. For example, you can try it out with the following commands

$Error[0].Exception.Message
$Error[0].CategoryInfo
$Error[0].TargetObject

#write error into the custom errorvariable
Get-Content "C:\filenotpresent.txt" -ErrorVariable myErrors

# Using $Error (this keeps a log of all errors)
Get-Content "nonexistentfile.txt"
$error   # Shows the error log (contains all errors)

# Using -ErrorVariable (temporary basket, replaces old errors)
Get-Content "anotherNonexistentFile.txt" -ErrorVariable myErrors
$myErrors   # Only has the new error

# To add more errors to the same basket:
Get-Content "anotherNonexistentFile.txt" -ErrorVariable +myErrors


#Controlling error behavior



#Here are some examples using the ErrorAction parameter. First, let us generate an error as follows
Get-Item "C:\not-here.txt"
Write-Host "`n Script continues after error" -BackgroundColor Yellow


#Now, let us add -ErrorAction SilentlyContinue to the preceding command

Get-Item "C:\not-here.txt" -ErrorAction SilentlyContinue
Write-Host "`n Script continues after error" -BackgroundColor Yellow


#When using the stop value for the Error Action, shown as follows, our script will be stopped when an error happens
Get-Item "C:\not-here.txt" -ErrorAction Stop
Write-Host "`n Script is stopped this line will not be triggered" -BackgroundColor Yellow


#The ErrorActionPreference variable

Write-Host "Setting preference to Stop"
$ErrorActionPreference = "Stop"

Get-Item "C:\file-does-not-exist.txt"
Write-Host "You will not see this line if the file is missing"

Write-Host "Changing preference to Continue"
$ErrorActionPreference = "Continue"

Get-Item "C:\another-missing-file.txt"
Write-Host "This line runs even if the file is missing"



#############################################################
# GLOBAL SCOPE
#############################################################

# --- Global try-catch only sees errors from its own try ---
try {
    1 / 0                       # Error A (GLOBAL)
}catch {
    "Global catch: handled Error A"
}

# Call the function (function errors do NOT reach global try)
Test-Function



#############################################################
# FUNCTION SCOPE
#############################################################
function Test-Function {

    # --- Function try-catch only sees errors INSIDE function ---
    try {
        Get-Item "C:\NoFile.txt" -ErrorAction Stop   # Error B (FUNCTION)
    }
    catch {
        "Function catch: handled Error B"
    }
}



#############################################################
# NESTED SCOPE
#############################################################

try {
    # ----- outer scope ----
        
 try {  # ----- Inner scope -----
        $null.DoSomething()       # Error C (INNER SCOPE)
    }
    catch {
        "Inner catch: handled Error C"
    }    # ----- End inner scope -----


}
catch {
    # Outer catch does NOT see Error C because inner caught it
    "Outer catch: did NOT receive Error C"
}


#Catch only works with terminating errors


$ErrorActionPreference = "Stop"

try {
   Get-Item "C:\not-there.txt"
    Write-Host "This runs only if no error happens"
}
catch {
   Write-Host "`n Catched : Something went wrong. Error was caught." -BackgroundColor Red
}
finally {
   Write-Host "`n Finaly : This always runs, no matter what." -BackgroundColor Green
}


#Use throw to check conditions and stop early

$path = "C:\important-data.csv"

if (-not (Test-Path $path)) {
    throw "The file '$path' was not found. Stopping the script."
}


#Use throw inside catch blocks

$ErrorActionPreference = "Stop"

try {
    Get-Item "C:\no-file.txt"
}
catch {
    Write-Host "Logging: file not found. Now throwing a custom error..."
    throw "Custom error: required file was missing."
}



#Catch specific exceptions


$ErrorActionPreference = "Stop"

try {
    Get-Item "C:\does-not-exist.txt"
}
catch [System.Management.Automation.ItemNotFoundException] {
    Write-Host "The file was not found.`n" -BackgroundColor DarkMagenta
}
catch {
    Write-Host "Some other error happened.`n" -BackgroundColor DarkRed
}


#Find exception types

$Error[0].Exception.GetType().FullName



#Writing errors using .NET exceptions

try {
    # Simulating that a file was not found
    $FilePath = "C:\data.txt"
    if (-not (Test-Path $FilePath)) {
        throw [System.IO.FileNotFoundException]::new("The file could not be found.", $FilePath)
    }
}
catch [System.IO.FileNotFoundException] {
    Write-Host "Error: The file is missing. Please check the path."

    "Error details:"
    $_ | Format-List -Force
}
catch [System.ArgumentException] {
    Write-Host "Error: The function received a wrong value."
}
catch {
    Write-Host "An unknown error happened." # Do not use this in production code. It hides the real error. Better show the error message instead.
}




#Handling errors in loops

$Paths = @(
    "C:\temp\log1.txt",
    "C:\temp\log2.txt",
    "C:\temp\does-not-exist.txt"
)

foreach ($path in $Paths[0..1]) {
    New-Item -Path $path -ItemType File -Force | Out-Null
}

foreach ($path in $Paths) {
    try {
        $content = Get-Content -Path $path -ErrorAction Stop
        Write-Host "`nRead file: $path`n"
    }
    catch {
        Write-Error "`nFailed to read file: $path`n"
        $_.Exception.Message
    }
}


<#
When you run a native command (like an executable), 
most of them return an exit code. If the command worked, 
the exit code is usually 0. If something went wrong, 
it gives a number greater than 0, like 1, 2, 1603, or others, depending on the tool.
PowerShell stores this value in $LASTEXITCODE. Refer to the following code
#>

robocopy C:\Temp\Sourcefolder C:\Temp\DestinationFolder

if ($LASTEXITCODE -eq 0) {
    Write-Host "Copy was successful."
} else {
    Write-Host "Something went wrong. Exit code: $LASTEXITCODE"
}
