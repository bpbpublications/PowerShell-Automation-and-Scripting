
BeforeAll {
    . "$PSScriptRoot\createcsv.tests.ps1"
}

<#

Describe "createcsv.ps1" {

    It "should call Out-File with correct path and encoding" {

        Mock -CommandName Out-File -MockWith {return}

        # Run the script
        . "$PSScriptRoot\createcsv.ps1"

        # Check Out-File was called
        Should -Invoke -CommandName Out-File
    }
}

#>




Describe "createcsv.ps1" {

    It "should call Out-File with correct path and encoding" {

        # Flexible mock
        Mock -CommandName Out-File -MockWith {return}

        # Run the script
        . "$PSScriptRoot\createcsv.ps1"

        Should -Invoke -CommandName Out-File -Times 1 -ParameterFilter { $FilePath -eq "C:\PowerShell Automation\export.csv" -and $Encoding.BodyName -eq 'utf-8' }

      
    }
}