Describe "Get-Username function" {

    Context "when a valid user ID is given" {
        It "should return the correct username" {
            $result = Get-Username -UserId 101
            $result | Should -Be "ahmed.uje"
        }
    }

    Context "when an invalid user ID is given" {
        It "should return an error message" {
            { Get-Username -UserId 999 } | Should -Throw "User not found"
        }
    }
}