#Debugging with PowerShell


#Setting breakpoints and stepping through scripts

$UserName = "Ahmed"
$Email = "test@contoso.com"

Write-Host "User : $UserName"
Write-Host "Email : $Email"

#-#-#-#-#-#-#-#-#-#-#-#-#-#-#-#--#-#-#-



#Modifing Username

$UserName = "Ahmed"
$Email = "test@contoso.com"

Write-Host "User : $UserName"

$Username = "Ahmed appended string"

Write-Host "Email : $Email"

#-#-#-#-#-#-#-#-#-#-#-#-#-#-#-#--#-#-#-



#Debug inside a foreach loop

$Users = @("user1", "user2", "brokenuser", "user3")

foreach ($user in $Users) {
    
    Write-Host "Processing user: $user"

    if ($user -eq "brokenuser") {
        throw "Something went wrong for $user"
    }

    Write-Host "$user processed successfully"
}



#-#-#-#-#-#-#-#-#-#-#-#-#-#-#-#--#-#-#-