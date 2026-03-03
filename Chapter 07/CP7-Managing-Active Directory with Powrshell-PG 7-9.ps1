#Bulk user creation from a CSV file

#import users csv
$users = Import-Csv "C:\Automation\users.csv" -Delimiter ';'

foreach ($user in $users) {

    $displayName = "$($user.GivenName) $($user.Surname)"
    $upn = "$($user.GivenName)$($user.Surname)@demo.local"
    $password = ConvertTo-SecureString "P@ssword123" -AsPlainText -Force

    $userParams = @{
        Name              = $displayName
        GivenName         = $user.GivenName
        Surname           = $user.Surname
        DisplayName       = $displayName
        SamAccountName    = $user.SamAccountName
        UserPrincipalName = $upn
        Path              = $user.OU
        AccountPassword   = $password
        Enabled           = $true
    }

    # Create user
    New-ADUser @userParams
}


