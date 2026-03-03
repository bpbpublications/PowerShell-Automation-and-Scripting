


$user = New-ADUser -Name "ahmed.ujeznovic" -PassThru
Set-ADUser -Identity $user.SamAccountName -Department "IT"