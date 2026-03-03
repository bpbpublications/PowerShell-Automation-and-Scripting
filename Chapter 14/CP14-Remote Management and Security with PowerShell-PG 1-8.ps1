#Enabling and configuring PowerShell Remoting

# Enable PowerShell Remoting on the local machine
Enable-PSRemoting -Force

#Trusted hosts for workgroup machines

Set-Item WSMan:\localhost\Client\TrustedHosts "RemoteComputerName"


#Connecting to remote machines

#Interactive session

$RemotingServer = "DC01"
Enter-PSSession -ComputerName $RemotingServer

#Exit the session
Exit-PSSession

#One-to-Many Remoting

$RemoteServers = @("DC01", "SQL01")

#Run a command on multiple remote servers
Invoke-Command -ComputerName $RemoteServers -ScriptBlock {
    Get-Process | Select-Object -First 5
}


#using credentials

$cred = Get-Credential
Invoke-Command -ComputerName DC01 -Credential $cred -ScriptBlock { whoami }


#Creating and reusing sessions

$RemotingServer = "DC01"
$session = New-PSSession -ComputerName $RemotingServer

#Use the session to run commands
Invoke-Command -Session $session -ScriptBlock { Get-ComputerInfo }

#Close the session after use
Remove-PSSession -Session $session

#Listing active sessions
Get-PSSession

#To close all open sessions at once, the following command can be used
Get-PSSession | Remove-PSSession

