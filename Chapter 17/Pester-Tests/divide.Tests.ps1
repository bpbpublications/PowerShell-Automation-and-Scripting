BeforeAll {
    . "$PSScriptRoot\Divide.ps1"
}

Describe "Divide-Numbers function" {

    It "returns 5 when dividing 10 by 2" {
        $result = Divide-Numbers -a 10 -b 2
        $result | Should -Be 5
    }

    It "throws an error when dividing by zero" {
        { Divide-Numbers -a 10 -b 0 } | Should -Throw "You cannot divide by zero"
    }


}
