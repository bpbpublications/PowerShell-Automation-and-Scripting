#Managing permissions in Active Directory

#View permissions on an AD object

$OU = "OU=IT-Department,DC=demo,DC=local"
$acl = Get-Acl "AD:$OU"
$acl.Access



#Set permissions on an AD object

$ouPath = "LDAP://OU=IT-Department,DC=demo,DC=local"
$entry = New-Object System.DirectoryServices.DirectoryEntry($ouPath)

# Get current security descriptor
$acl = $entry.ObjectSecurity

# Define the identity to delegate to
$ntAccount = New-Object System.Security.Principal.NTAccount("demo.local\mseidl")
$identity = $ntAccount.Translate([System.Security.Principal.SecurityIdentifier])

# Define rights and access
$rights = [System.DirectoryServices.ActiveDirectoryRights]::ReadProperty
$type = [System.Security.AccessControl.AccessControlType]::Allow
$inherit = [System.DirectoryServices.ActiveDirectorySecurityInheritance]::All

# Create the access rule
$rule = New-Object System.DirectoryServices.ActiveDirectoryAccessRule(
    $identity,
    $rights,
    $type,
    [guid]::Empty,
    $inherit
)

# Add the rule and apply it
$acl.AddAccessRule($rule)
$entry.ObjectSecurity = $acl
$entry.CommitChanges()






#Remove permissions from an AD object

$ouPath = "LDAP://OU=IT-Department,DC=demo,DC=local"
$entry = New-Object System.DirectoryServices.DirectoryEntry($ouPath)
$acl = $entry.ObjectSecurity
$acl.Access | Where-Object { $_.IdentityReference -like "*mseidl*" }

# Build identity
$ntAccount = New-Object System.Security.Principal.NTAccount("demo.local\mseidl")
$identity = $ntAccount.Translate([System.Security.Principal.SecurityIdentifier])

# Rebuild the exact same rule
$ruleToRemove = New-Object System.DirectoryServices.ActiveDirectoryAccessRule (
    $identity,
    [System.DirectoryServices.ActiveDirectoryRights]::ReadProperty,
    [System.Security.AccessControl.AccessControlType]::Allow,
    [Guid]::Empty,
    [System.DirectoryServices.ActiveDirectorySecurityInheritance]::All
)
# Remove and commit
$acl.RemoveAccessRule($ruleToRemove)
$entry.ObjectSecurity = $acl
$entry.CommitChanges()
