#Working with constrained endpoints

#enter a remote session with limited capabilities
Enter-PSSession -ComputerName DC01 -ConfigurationName LimitedSession


#Creating a constrained endpoint

New-PSSessionConfigurationFile `
-SessionType RestrictedRemoteServer `
-VisibleCmdlets 'Get-Service', 'Restart-Service' `
-Path 'C:\LimitedSession.pssc'

#Register the constrained endpoint on the remote machine
Register-PSSessionConfiguration -Name LimitedSession -Path 'C:\LimitedSession.pssc'


#Connecting to the constrained endpoint
$RemotingServer = "DC01"
Enter-PSSession -ComputerName $RemotingServer -ConfigurationName LimitedSession



#Assigning access to the endpoint

Set-PSSessionConfiguration -Name LimitedSession -ShowSecurityDescriptorUI


#Disabling or removing an endpoint

#disable the endpoint
Disable-PSSessionConfiguration -Name LimitedSession

#remove the endpoint
Unregister-PSSessionConfiguration -Name LimitedSession

