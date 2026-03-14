[CmdletBinding()]
param(
    [int]$MinimumFreeSpaceGb = 10
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

function Assert-Admin {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw "Administrator privilege is required. Run this script in an elevated PowerShell."
    }
}

Write-Host "=== Windows host validation ==="
Assert-Admin

$os = Get-CimInstance Win32_OperatingSystem
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
$system = Get-CimInstance Win32_ComputerSystem
$cDrive = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"

$freeGb = [math]::Round($cDrive.FreeSpace / 1GB, 2)
$memoryGb = [math]::Round($system.TotalPhysicalMemory / 1GB, 2)
$vFirmware = $cpu.VirtualizationFirmwareEnabled

Write-Host ("OS: {0} ({1})" -f $os.Caption, $os.Version)
Write-Host ("CPU: {0}" -f $cpu.Name)
Write-Host ("RAM(GB): {0}" -f $memoryGb)
Write-Host ("C: free space(GB): {0}" -f $freeGb)
Write-Host ("Virtualization firmware enabled: {0}" -f $vFirmware)

if (-not $vFirmware) {
    Write-Warning "VirtualizationFirmwareEnabled is false. WSL2 may fail until BIOS/UEFI virtualization is enabled."
}

if ($freeGb -lt $MinimumFreeSpaceGb) {
    throw "Insufficient free space. Minimum required: $MinimumFreeSpaceGb GB, current: $freeGb GB"
}

Write-Host "Validation completed."
