#Creating virtual machines in Azure with PowerShell

#Install required PowerShell modules

$Modules = ("Az.Accounts","Az.Resources","Az.Network","Az.Compute")
$SCOPE = "AllUsers"

foreach($module in $modules){
    Install-Module $module -Scope $SCOPE -AllowClobber -force
    Import-Module $module
}
#}


#Connect to Azure and set subscription

Connect-AzAccount
Set-AzContext -SubscriptionId "subscription-id"


#Create the resource group

New-AzResourceGroup -Name $resourceGroup -Location $location



#Create a virtual network and subnet

$vnet = New-AzVirtualNetwork -Name $vnetName -ResourceGroupName $resourceGroup -Location $location -AddressPrefix "10.0.0.0/16"
Add-AzVirtualNetworkSubnetConfig -Name $subnetName -AddressPrefix "10.0.1.0/24" -VirtualNetwork $vnet | Set-AzVirtualNetwork
$vnet = Set-AzVirtualNetwork -VirtualNetwork $vnet



#Create a public IP address #only for testing purposes

$publicIp = New-AzPublicIpAddress -Name $ipName -ResourceGroupName $resourceGroup -Location $location -AllocationMethod Dynamic


#Create the network interface

$subnet = Get-AzVirtualNetworkSubnetConfig -Name $subnetName -VirtualNetwork $vnet
$nic = New-AzNetworkInterface -Name $nicName -ResourceGroupName $resourceGroup -Location $location -SubnetId $subnet.Id -PublicIpAddressId $publicIp.Id


#Enter the admin credentials
$cred = Get-Credential -Message "Enter local admin account for VM"


#Configure the virtual machine

$feature = Get-AzProviderFeature -FeatureName UseStandardSecurityType -ProviderNamespace Microsoft.Compute

if ($feature.RegistrationState -ne "Registered") {

    Write-Output "Registering feature 'UseStandardSecurityType'..."
    Register-AzProviderFeature -FeatureName UseStandardSecurityType -ProviderNamespace Microsoft.Compute
    Write-Output "Feature 'UseStandardSecurityType' registered..."
    while ((Get-AzProviderFeature -FeatureName UseStandardSecurityType -ProviderNamespace Microsoft.Compute).RegistrationState -ne "Registered") {
        Start-Sleep -Seconds 5
    }
} else {
    Write-Output "Feature 'UseStandardSecurityType' is registered."
}


#prepare the VM settings, its OS, size, network, etc., shown as follows:

$vmConfig = New-AzVMConfig -VMName $vmName -VMSize $vmSize |
    Set-AzVMOperatingSystem -Windows -ComputerName $vmName -Credential $cred -ProvisionVMAgent -EnableAutoUpdate |
    Set-AzVMSourceImage -PublisherName "MicrosoftWindowsServer" -Offer "WindowsServer" -Skus "2022-datacenter" -Version "latest" |
    Add-AzVMNetworkInterface -Id $nic.Id


#Create the virtual machine

New-AzVM -ResourceGroupName $resourceGroup -Location $location -VM $vmConfig


#The connection via Remote Desktop (if using a public IP) will not work directly. For that, we must create a Network Security Group and allow RDP connections, shown as follows

# Create NSG
$nsgName = "$vmName-NSG"
$nsg = New-AzNetworkSecurityGroup -ResourceGroupName $resourceGroup -Location $location -Name $nsgName

# Allow RDP Inbound
$nsgRule = New-AzNetworkSecurityRuleConfig -Name "Allow-RDP" -Protocol "Tcp" -Direction "Inbound" -Priority 1000 `
    -SourceAddressPrefix "*" -SourcePortRange "*" -DestinationAddressPrefix "*" -DestinationPortRange 3389 -Access "Allow"

# Add the rule to the NSG
$nsg.SecurityRules.Add($nsgRule)
Set-AzNetworkSecurityGroup -NetworkSecurityGroup $nsg

# Associate NSG to NIC
$nic = Get-AzNetworkInterface -Name $nicName -ResourceGroupName $resourceGroup
$nic.NetworkSecurityGroup = $nsg
Set-AzNetworkInterface -NetworkInterface $nic



#Add tags with PowerShell

Set-AzResource -ResourceId (Get-AzVM -Name $vmName -ResourceGroupName $resourceGroup).Id `
-Tag @{ "Owner" = "Ahmed"; "Environment" = "Demo"; "Project" = "VM-Automation" } `
-Force

#tag the network interface as well

Set-AzResource -ResourceId (Get-AzNetworkInterface -Name $nicName -ResourceGroupName $resourceGroup).Id `
-Tag @{ "VM" = $vmName; "Type" = "NIC" } -Force


#PowerShell Desired State Configuration
<#
Configuration InstallIIS {
    Import-DscResource -ModuleName 'PSDesiredStateConfiguration'

    Node "localhost" {
        WindowsFeature IIS {
            Name = "Web-Server"
            Ensure = "Present"
        }
    }
}
#>
# Create the .mof file
$path = "C:\DSC\config"
InstallIIS -OutputPath $path

Start-DscConfiguration -Path $path -Wait -Force


<#
WARNING: Falling back to the previous MOD file or system defaults because the meta configuration mof does not exist or has either been corrupted or an invalid mof property has been set 
This warning shows up because the meta configuration is missing. For that, we have to execute the following code:
#>

<#

	[DSCLocalConfigurationManager()]
	Configuration SetLCM {
	    Node "localhost" {
	        Settings {
	            RefreshMode = 'Push'
	            AllowModuleOverwrite = $true
	            ConfigurationMode = 'ApplyAndAutoCorrect'
	        }
	    }
	}

#>
# Save and apply meta config
SetLCM -OutputPath "C:\DSC\Meta"
Set-DscLocalConfigurationManager -Path "C:\DSC\Meta"



#Start, stop, and deallocate VMs automatically


# Stop the VM
Stop-AzVM -ResourceGroupName $resourceGroup -Name $vmName -Force

# Check VM status
(Get-AZVM -ResourceGroupName $resourceGroup -Name $vmName -Status).Statuses[1]

# Start the VM
Start-AzVM -ResourceGroupName $resourceGroup -Name $vmName


#Stop all non-production VMs every night

$vms = Get-AzVM -ResourceGroupName $resourceGroup | Where-Object {
	    $_.Tags["Environment"] -eq "Demo"
	}

	foreach ($vm in $vms) {
	    Stop-AzVM -ResourceGroupName $resourceGroup -Name $vm.Name -Force
	}




<#
The following code can now be used in Azure Automation. 
It connects with the managed identity, filters VMs by tag, stops them, and logs each result. 
If anything goes wrong, you get a clear message.
#>

param (
    [Parameter(Mandatory = $true)]
    [string] $resourceGroup,

    [Parameter(Mandatory = $true)]
    [string] $tagName,

    [Parameter(Mandatory = $true)]
    [string] $tagValue
)

$ErrorActionPreference = "stop"

# Connect using the managed identity of the Automation Account
try {
    Connect-AzAccount -Identity
    Write-Output "Connected to Azure using managed identity."
}
catch {
    Write-Error "Failed to connect to Azure. $_"
    return
}
# Get all VMs in the resource group with the matching tag
try {
    $vms = Get-AzVM -ResourceGroupName $resourceGroup | Where-Object {
        $_.Tags[$tagName] -eq $tagValue
    }

    if (-not $vms) {
        Write-Output "No VMs found with tag '$tagName = $tagValue'. Nothing to stop."
        return
    }

    Write-Output "Found $($vms.Count) VM(s) with tag '$tagName = $tagValue' in resource group '$resourceGroup'."
}
catch {
    Write-Error "Failed to get VMs. $_"
    return
}
# Loop through the VMs and stop them
foreach ($vm in $vms) {
    try {
        Write-Output "Stopping VM: $($vm.Name)"
        $result = Stop-AzVM -ResourceGroupName $resourceGroup -Name $vm.Name -Force
        Write-Output "VM $($vm.Name) stopped. Status: $($result.Status)"
    }
    catch {
        Write-Error "Failed to stop VM $($vm.Name). $_"
    }
}


