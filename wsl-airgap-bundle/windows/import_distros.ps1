[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$RootfsPath,
    [string]$InstallRoot = "D:\WSL",
    [string]$PoCDistroName = "UbuntuLab",
    [switch]$Phase2
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

function Resolve-AbsolutePath {
    param([string]$PathValue)
    if ([IO.Path]::IsPathRooted($PathValue)) {
        return [IO.Path]::GetFullPath($PathValue)
    }
    return [IO.Path]::GetFullPath((Join-Path -Path (Get-Location) -ChildPath $PathValue))
}

function Ensure-DistroImported {
    param(
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)][string]$TargetPath,
        [Parameter(Mandatory = $true)][string]$Rootfs
    )
    $existing = wsl -l -q | ForEach-Object { $_.Trim() } | Where-Object { $_ -eq $Name }
    if ($existing) {
        Write-Host "Distro already exists: $Name (skip import)"
        return
    }

    if (-not (Test-Path -LiteralPath $TargetPath)) {
        New-Item -ItemType Directory -Path $TargetPath -Force | Out-Null
    }

    Write-Host "Importing distro '$Name' to '$TargetPath'..."
    wsl --import $Name $TargetPath $Rootfs --version 2 | Out-Host
}

$rootfsAbs = Resolve-AbsolutePath -PathValue $RootfsPath
if (-not (Test-Path -LiteralPath $rootfsAbs)) {
    throw "Rootfs not found: $rootfsAbs"
}

if (-not (Test-Path -LiteralPath $InstallRoot)) {
    New-Item -ItemType Directory -Path $InstallRoot -Force | Out-Null
}

if ($Phase2) {
    Ensure-DistroImported -Name "web-01" -TargetPath (Join-Path $InstallRoot "web-01") -Rootfs $rootfsAbs
    Ensure-DistroImported -Name "app-01" -TargetPath (Join-Path $InstallRoot "app-01") -Rootfs $rootfsAbs
    Ensure-DistroImported -Name "err-01" -TargetPath (Join-Path $InstallRoot "err-01") -Rootfs $rootfsAbs
} else {
    Ensure-DistroImported -Name $PoCDistroName -TargetPath (Join-Path $InstallRoot $PoCDistroName) -Rootfs $rootfsAbs
}

Write-Host "Import step completed."
