

BeforeAll {
 . "$PSScriptRoot\Math3.ps1"
}


Describe "Add-Numbers function" {

    It "adds 2 and 3 and returns 5" {
        $result = Add-Numbers -a 2 -b 3
        $result | Should -Be 5
    }

    It "adds 10 and -4 and returns 6" {
        $result = Add-Numbers -a 10 -b -4
        $result | Should -Be 6
    }
}


