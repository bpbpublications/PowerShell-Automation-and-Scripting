#Calling static membsers from .NET classes

$currentTime = [System.DateTime]::Now
Write-Host "Current date and time: $currentTime"

#generate random numbers
$randomNumber = [System.Math]::Round((Get-Random) * 100, 2)
Write-Host "Random number (0 to 100): $randomNumber"


#Creating instances of .NET classes

$customDate = New-Object System.DateTime(2025, 12, 24, 18, 30, 0)
Write-Host "Custom date: $customDate"


#Exploring .NET objects in PowerShell

# Use Get-Member to see all methods and properties

$currentTime = [System.DateTime]::Now
$currentTime | Get-Member


#Working with methods and properties

# Convert a string to uppercase using .NET method
$text = "hello world"
$upperText = $text.ToUpper()
Write-Host $upperText


#check if a file exists

$path = "C:\temp\MyFile.txt"
$exists = [System.IO.File]::Exists($path)

if ($exists) {
    Write-Host "The file exists."
} else {
    Write-Host "The file was not found."
}


#Combining paths using .NET methods -> very usefull
$folder = "C:\Logs"
$file = "output.log"

$fullPath = [System.IO.Path]::Combine($folder, $file)
Write-Host "Combined path: $fullPath"


#Combining paths using Join-Path cmdlet
$folder = "C:\Logs"
$file   = "output.log"

$fullPath = Join-Path -Path $folder -ChildPath $file

Write-Host "Combined path: $fullPath"


#casting and conversions

#Convert a string to an integer
[int]$number = "42"
Write-Host "Number: $number"

#Convert a string to a DateTime object
$date = [DateTime]::Parse("2025-30-04")
Write-Host "Parsed date: $date"

<#
TryParse is a method from many .NET types like Int32, Double, or DateTime. It tries to convert a string into that type.
If it works, you get the result. If not, you do not get an error, just a $false
#>

$stringValue = "123"
[int]$output = 0

$success = [int]::TryParse($stringValue, [ref]$output)

if ($success) {
    Write-Host "Parsed number: $output"
} else {
    Write-Host "Invalid number input"
}


# let us try to tryparse dates

$dateString = "2025-06-28"
[DateTime]$parsedDate = Get-Date

if ([DateTime]::TryParse($dateString, [ref]$parsedDate)) {
    Write-Host "Date is valid: $parsedDate"
} else {
    Write-Host "Invalid date format"
}


#Creating a ZIP file using .NET

Add-Type -AssemblyName System.IO.Compression.FileSystem

$sourceFolder = "C:\Temp\source"
$zipPath = "C:\Temp\Backup.zip"

[System.IO.Compression.ZipFile]::CreateFromDirectory($sourceFolder, $zipPath)
Write-Host "ZIP file created at $zipPath"


#Extracting a ZIP file using .NET


Add-Type -AssemblyName System.IO.Compression.FileSystem

$zipPath = "C:\Temp\Backup.zip"
$extractFolder = "C:\Temp\RestoredBackup"

[System.IO.Compression.ZipFile]::ExtractToDirectory($zipPath, $extractFolder)
Write-Host "ZIP file extracted to $extractFolder"



#Securing data using .NET in PowerShell

# Encryption function
function Encrypt-Text {
    param (
        [string]$plainText,
        [byte[]]$key,
        [byte[]]$iv
    )

    $aes = [System.Security.Cryptography.AesManaged]::new()
    $aes.Key = $key
    $aes.IV = $iv

    $encryptor = $aes.CreateEncryptor()
    $buffer = [System.Text.Encoding]::UTF8.GetBytes($plainText)

    $encryptedBytes = $encryptor.TransformFinalBlock($buffer, 0, $buffer.Length)
    [Convert]::ToBase64String($encryptedBytes)
}


# Decryption function

function Decrypt-Text {
    param (
        [string]$cipherText,
        [byte[]]$key,
        [byte[]]$iv
    )

    $aes = [System.Security.Cryptography.AesManaged]::new()
    $aes.Key = $key
    $aes.IV = $iv

    $decryptor = $aes.CreateDecryptor()
    $encryptedBytes = [Convert]::FromBase64String($cipherText)

    $plainBytes = $decryptor.TransformFinalBlock($encryptedBytes, 0, $encryptedBytes.Length)
    [System.Text.Encoding]::UTF8.GetString($plainBytes)
}

#generate sampple key and iv

$key = (1..16) | ForEach-Object { Get-Random -Minimum 0 -Maximum 256 }
$iv  = (1..16) | ForEach-Object { Get-Random -Minimum 0 -Maximum 256 }

$secret = "My super secret text"
$encrypted = Encrypt-Text -plainText $secret -key $key -iv $iv
Write-Host "Encrypted: $encrypted"

$decrypted = Decrypt-Text -cipherText $encrypted -key $key -iv $iv
Write-Host "Decrypted: $decrypted"




#Writing to a file with StreamWriter

$logPath = "C:\Temp\stream-log.txt"
$stream = New-Object System.IO.StreamWriter($logPath, $true, [System.Text.Encoding]::UTF8)

$stream.WriteLine("Log entry started at $(Get-Date)")
$stream.WriteLine("Something important happened")
$stream.WriteLine("Log entry ended at $(Get-Date)")

$stream.Close()


#Reading from a file with StreamReader

$reader = [System.IO.StreamReader]::new("C:\Temp\stream-log.txt")

while (!$reader.EndOfStream) {
    $line = $reader.ReadLine()
    Write-Host "Line: $line"
}

$reader.Close()



#Working with binary files

# Reading binary data from a file
$bytes = [System.IO.File]::ReadAllBytes("C:\temp\source\AA.png")
Write-Host "Loaded $($bytes.Length) bytes"

# Writing binary data to a new file
[System.IO.File]::WriteAllBytes("C:\temp\source\AA-copy.png", $bytes)



#Building strings with StringBuilder

$stringBuilder = New-Object System.Text.StringBuilder

[void]$stringBuilder.AppendLine("Report Summary")
[void]$stringBuilder.AppendLine("---------------")
[void]$stringBuilder.AppendLine("Date: $(Get-Date)")
[void]$stringBuilder.AppendLine("Status: Completed")

$finalText = $stringBuilder.ToString()
Write-Host $finalText



#create a CSV file by building the content through a String Builder

$folder = "C:\Logs"
$file   = "report.csv"
$path   = Join-Path $folder $file

# we are creating the folder if it does not exist
if (-not (Test-Path $folder)) {
    New-Item -Path $folder -ItemType Directory | Out-Null
}

# then we starting to Build the CSV
$stringBuilder = New-Object System.Text.StringBuilder

# Header
[void]$stringBuilder.AppendLine("Name,Age,City")

# Rows
[void]$stringBuilder.AppendLine("John,32,London")
[void]$stringBuilder.AppendLine("Anna,27,Berlin")
[void]$stringBuilder.AppendLine("Mark,45,Salzburg")

# Convert to text
$csvText = $stringBuilder.ToString()

# Save the file
$csvText | Set-Content -Path $path -Encoding UTF8

Write-Host "CSV created at: $path"


#Formatting numbers

# Format a number as currency
$price = 1999.5
$currencyFormat = $price.ToString("C")
Write-Host "Price: $currencyFormat"


# Format a number with a specific culture
$number = 3.14159
$rounded = $number.ToString("F2")
Write-Host "Rounded: $rounded"


#Formatting dates

$now = [DateTime]::Now
$isoDate = $now.ToString("yyyy-MM-dd")
Write-Host "ISO Date: $isoDate" # -> ISO Date: 2025-06-27


# US style format
$usDate = $now.ToString("MM/dd/yyyy")
Write-Host "US Format: $usDate" # -> US Format: 06/27/2025


# Full timestamp
$timestamp = $now.ToString("yyyy-MM-ddTHH:mm:ss")
Write-Host "Timestamp: $timestamp" # -> Timestamp: 2025-06-27T14:30:00


# Human-readable
$longDate = $now.ToString("dddd, MMMM dd, yyyy")
Write-Host "Long Date: $longDate"  # -> Long Date: Friday, June 27, 2025



#Convert bytes to Base64

$path = "C:\temp\source\AA.png"
$bytes = [System.IO.File]::ReadAllBytes($path)

$base64 = [Convert]::ToBase64String($bytes)
Write-Host "Base64 string (first 100 chars): $($base64.Substring(0,100))"

#Convert Base64 back to bytes

$decodedBytes = [Convert]::FromBase64String($base64)
[System.IO.File]::WriteAllBytes("C:\temp\source\AA-decoded.png", $decodedBytes)
Write-Host "File has been restored"


#Padding numbers with leading zeros
$invoiceNumber = 42
$padded = $invoiceNumber.ToString("D5")
Write-Host "Invoice Number: $padded"


