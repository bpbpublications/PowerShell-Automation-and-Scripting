function New-UserObject {
    param (
        [string]$FirstName,
        [string]$LastName
    )

    [PSCustomObject]@{
        FullName = "$FirstName $LastName"
        Email    = "$FirstName.$LastName@example.com"
    }
}