#Viewing existing permissions using Get-Acl

Get-Acl -Path "$logFolder" | select owner, AccessToString | fl


#Modifying access with Set-Acl

$path = "C:\PowerShell Automation\Logs"
$user = "windev2407eval\user"

# Create the folder if it does not exist
if (-not (Test-Path $path)) {
    New-Item -Path $path -ItemType Directory
}

# Get current ACL
$acl = Get-Acl $path

# Create new access rule
$accessRule = New-Object System.Security.AccessControl.FileSystemAccessRule(
    $user, "Modify", "ContainerInherit,ObjectInherit", "None", "Allow"
)

# Add the rule and apply it
$acl.AddAccessRule($accessRule)
Set-Acl -Path $path -AclObject $acl



