Describe "Math Test" {
    It "adds 2 and 3 correctly" {
        $result = 2 + 3
        $result | Should -Be 5
    }

    It "multiplies 4 and 5 correctly" {
        $result = 4 * 5
        $result | Should -Be 20
    }
}




