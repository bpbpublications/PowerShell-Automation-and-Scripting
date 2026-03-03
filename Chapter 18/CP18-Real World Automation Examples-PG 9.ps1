#Define the domain controller and UPN suffix
$Server = 'DC1'
$DomainSuffix = '@powershelllab.local'
	
# List of users to create 
$users = @(
    @{ FirstName = "Ahmed"; LastName = "Uzejnovic" }
    @{ FirstName = "Ena"; LastName = "Uzejnovic" }
    @{ FirstName = "Michael"; LastName = "Seidl" }
    @{ FirstName = "Peter"; LastName = "Huber" }
    @{ FirstName = "Maximilian"; LastName = "Mustermann" }
    @{ FirstName = "Stefanie"; LastName = "Groß" }
    @{ FirstName = "Hans"; LastName = "Van den Bosch" }
    @{ FirstName = "Jonas"; LastName = "De Vries" }
    @{ FirstName = "Sandra"; LastName = "Müller" }
    @{ FirstName = "Elias"; LastName = "Vandenbrande" }
    @{ FirstName = "Maximilian"; LastName = "Mustermann" }
    @{ FirstName = "Maximilian"; LastName = "Mustermann" }
    @{ FirstName = "Maximilian"; LastName = "Mustermann" }
    @{ FirstName = "Maximilian"; LastName = "Mustermann" }
    @{ FirstName = "Maximilian"; LastName = "Mustermann" }
    @{ FirstName = "Maximilian"; LastName = "Mustermann" }
    @{ FirstName = "Maximilian"; LastName = "Mustermann" }
    @{ FirstName = "Maximilian"; LastName = "Mustermann" }
    @{ FirstName = "Maximilian"; LastName = "Mustermann" }
)
	
# List of common name prefixes we want to skip (like 'van', 'de', ...)
$CommonPrefixes = @("van", "von", "de", "den", "der", "di", "la", "le", "du", "da", "vanden", "vander")
	
# This function replaces German special characters (ä, ö, ß ...) with safe text, you can add more replacements as needed
function Remove-SpecialCharacters {
    param ([string]$Text)
    $Text = $Text -replace 'ä', 'ae'
    $Text = $Text -replace 'ö', 'oe'
    $Text = $Text -replace 'ü', 'ue'
    $Text = $Text -replace 'ß', 'ss'
    $Text = $Text -replace 'Ä', 'Ae'
    $Text = $Text -replace 'Ö', 'Oe'
    $Text = $Text -replace 'Ü', 'Ue'
    return $Text
}
	
# This function removes name prefixes like 'van' or 'de' from the last name
function Get-CleanLastName {
    param ([string]$lastName)
	
    $lastName = Remove-SpecialCharacters $lastName
    $parts = $lastName -split '\s+'
    $filteredParts = $parts | Where-Object { $_.ToLower() -notin $CommonPrefixes }
	    
    # If everything was a prefix, return the original name
    if ($filteredParts.Count -eq 0) {
        return $lastName.ToLower()
    }
	
    # Return the cleaned last name without spaces
    return ($filteredParts -join '').ToLower()
}
	
# This function builds a unique logon name (SamAccountName) from last and first name
function Get-LogonName {
    param (
        [string]$FirstName,
        [string]$LastName
    )
	
    $cleanLast = Get-CleanLastName -lastName $LastName
    $cleanFirst = Remove-SpecialCharacters $FirstName.ToLower()
	
    # Build the base logon name with up to 5 characters from last name and the rest from first name (  max 8)
    $lastPartLength = [Math]::Min(5, $cleanLast.Length)
    $firstPartLength = 8 - $lastPartLength
    $logonBase = $cleanLast.Substring(0, $lastPartLength)
    $logonRest = $cleanFirst.Substring(0, [Math]::Min($firstPartLength, $cleanFirst.Length))
    $logon = $logonBase + $logonRest
	
    # Now check if this name already exists – if yes, try a new variation
    $attempt = 0
    while (Get-ADUser -Filter { SamAccountName -eq $logon } -Server $Server) {
        $attempt++
	        
        # Try next letter from the first name
        if ($attempt + $firstPartLength -le $cleanFirst.Length) {
            $logon = $logonBase + $cleanFirst.Substring(0, $firstPartLength - 1) + $cleanFirst[$firstPartLength - 1 + $attempt]
        }
        else {
            # If we run out of letters, repeat characters from lastname name
            $repeatChar = $cleanLast[($attempt - 1) % $cleanLast.Length]
            $logon = $logonBase + $cleanFirst.Substring(0, $firstPartLength - 1) + $repeatChar
        }
    }
	
    return $logon
}
	
# Now loop through each user and create them in Active Directory
foreach ($user in $users) {
    try {
        $firstName = $user.FirstName
        $lastName = $user.LastName
	
        # Generate a unique logon name using our custom logic
        $logonName = Get-LogonName -FirstName $firstName -LastName $lastName
        $upn = "$logonName$DomainSuffix"
	
        # Set the Common Name (CN) and make sure it is unique too
        $cnName = "$firstName $lastName"
        $dnName = $cnName
        $i = 1
        while (Get-ADUser -LDAPFilter "(cn=$dnName)" -Server $Server) {
            $dnName = "$cnName $i"
            $i++
        }
	
        # Now create the user with all the values
        New-ADUser `
            -Name $dnName `
            -GivenName $firstName `
            -Surname $lastName `
            -SamAccountName $logonName `
            -UserPrincipalName $upn `
            -AccountPassword (ConvertTo-SecureString "Lab2025!156@123" -AsPlainText -Force) `
            -Enabled $true `
            -Server $Server `
            -ErrorAction Stop
	
        Write-Host "Created: $firstName $lastName -> $logonName (CN: $dnName)"
    }
    catch {
        Write-Host "Error creating $($user.FirstName) $($user.LastName): $($_.Exception.Message)" -ForegroundColor Red
    }
}