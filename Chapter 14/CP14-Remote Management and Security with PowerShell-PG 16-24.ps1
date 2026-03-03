#Just Enough Administration

#Role capability file

#stored under

C:\Program Files\WindowsPowerShell\Modules\YourModuleName\RoleCapabilities\

#Session configuration file

#Creating a role capability file
#As a first step, we create a Custom Module folder, and in it, the RoleCapabilities folder
New-Item -Type Directory -Path "C:\Program Files\WindowsPowerShell\Modules\ServiceDeskTools\RoleCapabilities\"

#This creates a template file that contains all the available settings
New-PSRoleCapabilityFile -Path "C:\Program Files\WindowsPowerShell\Modules\ServiceDeskTools\RoleCapabilities\ServiceDeskRole.psrc"


#we will allow only two cmdlets and one external command

VisibleCmdlets = @(
    'Get-Service',
    'Restart-Service'
)
	
VisibleExternalCommands = @(
    'C:\Tools\RestartPrinterService.bat'
	)


#It is also possible to allow only specific parameters for a cmdlet

VisibleCmdlets = @(
    @{ Name = 'Restart-Service'; Parameters = @{ Name = 'Name' } },
    'Get-Service'
)



<#
Let us say the goal is to allow Service Desk users to only restart the Spooler service. 
This can be controlled by defining exactly which cmdlet is allowed, 
which parameter can be used, and which value is accepted for that parameter
#>

VisibleCmdlets = @(
    @{
        Name = 'Restart-Service'
        Parameters = @{
            Name = 'Name'
            ValidateSet = @('Spooler')
        }
    },
    'Get-Service'
)



#Creating a Session Configuration file

New-PSSessionConfigurationFile -Path 'C:\JEA\ServiceDeskSession.pssc'


<#
In this file, the most important part is the RoleDefinitions section. 
This links users or groups to specific JEA roles. 
Each role points to a .psrc file inside a module. Refer to the following code
#>

RoleDefinitions = @{
    'DEMO\ServiceDesk' = @{ RoleCapabilities = 'ServiceDeskRole' }
}


#Register the JEA endpoint

Register-PSSessionConfiguration -Name ServiceDeskSession -Path 'C:\JEA\ServiceDeskSession.pssc'


#Connect to the JEA ServiceDesk endpoint

Enter-PSSession -ComputerName DC01 -ConfigurationName ServiceDeskSession

