

BeforeAll {
    . "$PSScriptRoot\New-UserObject.ps1"
}

Describe "New-UserObject" {
    It "returns the correct FullName and Email" {
        $user = New-UserObject -FirstName "ahmed" -LastName "ujeznovic"

        $user.FullName | Should -Be "ahmed ujeznovic"
        $user.Email    | Should -Be "ahmed.ujeznovic@example.com"
    }
}