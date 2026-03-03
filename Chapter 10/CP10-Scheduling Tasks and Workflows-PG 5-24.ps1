#Setting up Azure Automation and creating Runbooks

#https://learn.microsoft.com/en-us/azure/automation/overview


#Runbook code

Write-Output "Hello from Azure Automation!"

# Check if it runs on a Hybrid Worker
if ($env:COMPUTERNAME -notlike "*SANDBOXHOST*") {
    Write-Output "Running on a Hybrid Worker (local machine): $($env:COMPUTERNAME)"
} else {
    Write-Output "Running in Azure Sandbox Environment : $($env:COMPUTERNAME)"
}
# Output the Job ID
$jobId = $PSPrivateMetadata.JobId.Guid
Write-Output "Job ID: $jobId"


