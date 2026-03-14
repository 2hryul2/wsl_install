[CmdletBinding()]
param(
    [string]$InstallerPath = ""
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

Write-Host "=== Install WSL runtime (offline optional) ==="

if ($InstallerPath -ne "") {
    if (-not (Test-Path -LiteralPath $InstallerPath)) {
        throw "Installer not found: $InstallerPath"
    }

    $extension = [IO.Path]::GetExtension($InstallerPath).ToLowerInvariant()
    if ($extension -eq ".msi") {
        Write-Host "Installing MSI: $InstallerPath"
        Start-Process -FilePath "msiexec.exe" -ArgumentList @("/i", "`"$InstallerPath`"", "/qn", "/norestart") -Wait -NoNewWindow
    } elseif ($extension -eq ".msixbundle" -or $extension -eq ".msix") {
        Write-Host "Installing MSIX: $InstallerPath"
        Add-AppxPackage -Path $InstallerPath
    } else {
        throw "Unsupported installer type: $InstallerPath"
    }
} else {
    Write-Host "No offline installer path provided; skipping explicit runtime install step."
}

Write-Host "Configuring default WSL version to 2..."
wsl --set-default-version 2 | Out-Host

Write-Host "WSL runtime step completed."
