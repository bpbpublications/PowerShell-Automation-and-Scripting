function Get-DiskInfo {
    Get-PSDrive -PSProvider FileSystem | Select-Object Name, Free, Used, @{Name = "UsedPercent"; Expression = { [math]::Round(($_.Used / ($_.Used + $_.Free)) * 100, 2) } }
}

Export-ModuleMember -Function Get-DiskInfo