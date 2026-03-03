

Describe "Create and Update AD User" {

    It "should create and update the same user" {

        # Fake return object for New-ADUser
        $fakeUser = [PSCustomObject]@{
            SamAccountName = "ahmed.ujeznovic"
            DistinguishedName = "CN=ahmed.ujeznovic,OU=Users,DC=contoso,DC=local"
        }

        Mock -CommandName New-ADUser -MockWith { return $fakeUser }
        Mock -CommandName Set-ADUser  -MockWith { return }

        . "$PSScriptRoot\CreateAndUpdateUser.ps1"

    
        Assert-MockCalled -CommandName New-ADUser -Times 1

    
        Assert-MockCalled -CommandName Set-ADUser -ParameterFilter {
            $Identity -eq "ahmed.ujeznovic" -and $Department -eq "IT"
        } -Times 1
    }
}
