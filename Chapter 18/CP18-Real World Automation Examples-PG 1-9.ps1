#Install Automated Lab

Install-Module AutomatedLab -SkipPublisherCheck -AllowClobber

#verify installation
Get-Module -Name AutomatedLab -ListAvailable | Select-Object Name, Version, Path

#check telemetry

#  Disable (which is already the default) and in addition skip dialog
[Environment]::SetEnvironmentVariable('AUTOMATEDLAB_TELEMETRY_OPTIN', 'false', 'Machine')
$env:AUTOMATEDLAB_TELEMETRY_OPTIN = 'false'

# Enable
[Environment]::SetEnvironmentVariable('AUTOMATEDLAB_TELEMETRY_OPTIN', 'true', 'Machine')
$env:AUTOMATEDLAB_TELEMETRY_OPTIN = 'true'


#Enable Lab Host Remoting

Enable-LabHostRemoting -Force


#Set PS Config

Set-PSFConfig -Module AutomatedLab -Name LabAppDataRoot -Value C:\Users\<username>\.alConfig -PassThru | Register-PSFConfig


#New LAB Source Folder 

New-LabSourcesFolder -DriveLetter C

#Copy Iso Files to LAB Sources 

Copy-Item "C:\ISO\WindowsServer2025.iso" -Destination "C:\LabSources\ISOs"
Copy-Item "C:\ISO\Win11_24H2.iso" -Destination "C:\LabSources\ISOs"


#Get-LabAvailableOperatingSystems

Get-LabAvailableOperatingSystem -Path C:\LabSources


#Create New Lab


$labName = 'ActiveDirectoryLab'

New-LabDefinition -Name $labName -DefaultVirtualizationEngine HyperV


#Add LAB ISO Images

Add-LabIsoImageDefinition -Name WS2025 -Path "C:\LabSources\ISOs\WindowsServer2025.iso"
Add-LabIsoImageDefinition -Name Win11_24H2 -Path "C:\LabSources\ISOs\Win11_24H2_English_x64.iso"

#Add Lab Virtual Network

Add-LabVirtualNetworkDefinition -Name $labName -AddressSpace 192.168.82.0/24

#Set LAB Credential

Set-LabInstallationCredential -Username labtestuser -Password Somepass1
Add-LabDomainDefinition -Name powershelllab.local -AdminUser labtestuser -AdminPassword Somepass1



#Add LAB Machines

Add-LabMachineDefinition -Name DC1 -Memory 8GB -Network $labName -DomainName powershelllab.local -Roles RootDC `
    -ToolsPath $labSources\Tools -OperatingSystem 'Windows Server 2025 Standard (Desktop Experience)' -DnsServer1 192.168.82.3 -Gateway 192.168.82.1


Add-LabMachineDefinition -Name Client01 -Memory 4GB -Network $labName `
-DomainName powershelllab.local -ToolsPath $labSources\Tools -OperatingSystem 'Windows 11 Pro' -DnsServer1 192.168.82.3 -Gateway 192.168.82.1

#Install the LAB

Install-Lab -verbose


#connect to the lab

Show-LabDeploymentSummary

Enter-LabPSSession -ComputerName DC1


Connect-LabVM -ComputerName DC1




