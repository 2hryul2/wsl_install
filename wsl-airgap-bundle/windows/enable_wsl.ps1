[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

Write-Host "=== Enable WSL features ==="

$features = @(
    "Microsoft-Windows-Subsystem-Linux",
    "VirtualMachinePlatform"
)

foreach ($feature in $features) {
    Write-Host "Enabling feature: $feature"
    dism /online /enable-feature /featurename:$feature /all /norestart | Out-Host
}

Write-Host "Feature enablement requested."
Write-Host "If this is the first run on the host, reboot before continuing."
