
#Sample PowerShell commands to explore cmdlets

# Retrieves all available cmdlets, functions, workflows, aliases, and scripts
Get-Command 

# Retrieves all cmdlets related to processes
Get-Command -Name *Process* 

# Retrieves all cmdlets with the verb 'Get'
Get-Command -Verb Get 

# Retrieves all cmdlets with the noun 'Service'
Get-Command -Noun Service 

# Retrieves all cmdlets in the Microsoft.PowerShell.Management module
Get-Command -Module Microsoft.PowerShell.Management 

# Retrieves all cmdlets in the Microsoft.PowerShell.Management module with the noun 'EventLog'
Get-Command -Module Microsoft.PowerShell.Management -Noun eventlog 

# Retrieves the syntax of the Get-Process cmdlet
Get-Command Get-Process -Syntax 