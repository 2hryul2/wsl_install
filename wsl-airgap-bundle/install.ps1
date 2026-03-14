[CmdletBinding()]
param(
    [switch]$ValidateOnly,
    [switch]$SkipRuntimeInstall,
    [switch]$SkipImport,
    [switch]$SkipBootstrap,
    [switch]$Phase2,
    [string]$WslRuntimeInstallerPath = "",
    [string]$RootfsPath = "",
    [string]$InstallRoot = "D:\WSL",
    [string]$PoCDistroName = "UbuntuLab",
    [string]$PoCHostname = "ubuntulab",
    [string]$PoCUser = "labadmin",
    [string]$PoCPassword = "ChangeMeNow!",
    [string]$BootstrapPackagePath = "",
    [string]$BootstrapAuthMode = "password",
    [switch]$SkipPortProxy
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

function Resolve-BundlePath {
    param([string]$RelativePath)
    return Join-Path -Path $PSScriptRoot -ChildPath $RelativePath
}

function Convert-WindowsPathToWslPath {
    param([Parameter(Mandatory = $true)][string]$WindowsPath)
    $full = [IO.Path]::GetFullPath($WindowsPath)
    $drive = $full.Substring(0, 1).ToLowerInvariant()
    $rest = $full.Substring(2).Replace("\", "/")
    return "/mnt/$drive$rest"
}

function Invoke-CheckedScript {
    param(
        [Parameter(Mandatory = $true)][string]$ScriptPath,
        [Parameter(Mandatory = $false)][string[]]$ScriptArgs = @()
    )
    if (-not (Test-Path -LiteralPath $ScriptPath)) {
        throw "Script not found: $ScriptPath"
    }
    & $ScriptPath @ScriptArgs
}

$windowsDir = Resolve-BundlePath "windows"
$linuxDir = Resolve-BundlePath "linux"
$defaultRootfsPath = Resolve-BundlePath "linux\ubuntu-rootfs.tar.gz"
$defaultPackagesDir = Resolve-BundlePath "linux\packages"
$defaultRuntimeDir = Resolve-BundlePath "windows\runtime"
$phase = if ($Phase2) { "phase2" } else { "phase1" }

Write-Host "=== WSL Airgap Installer ($phase) ==="

if ([string]::IsNullOrWhiteSpace($RootfsPath)) {
    $RootfsPath = $defaultRootfsPath
}
if (-not [IO.Path]::IsPathRooted($RootfsPath)) {
    $RootfsPath = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot $RootfsPath))
}

if ([string]::IsNullOrWhiteSpace($BootstrapPackagePath)) {
    $debCount = (Get-ChildItem -Path $defaultPackagesDir -Filter *.deb -ErrorAction SilentlyContinue | Measure-Object).Count
    if ($debCount -gt 0) {
        $BootstrapPackagePath = Convert-WindowsPathToWslPath -WindowsPath $defaultPackagesDir
    } else {
        $BootstrapPackagePath = ""
    }
}

Invoke-CheckedScript -ScriptPath (Join-Path $windowsDir "validate_windows.ps1")
if ($ValidateOnly) {
    Write-Host "Validation-only mode completed."
    exit 0
}

Invoke-CheckedScript -ScriptPath (Join-Path $windowsDir "enable_wsl.ps1")

if (-not $SkipRuntimeInstall) {
    if ([string]::IsNullOrWhiteSpace($WslRuntimeInstallerPath) -and (Test-Path -LiteralPath $defaultRuntimeDir)) {
        $detectedRuntime = Get-ChildItem -Path $defaultRuntimeDir -Filter *.msi -File -ErrorAction SilentlyContinue |
            Sort-Object LastWriteTime -Descending |
            Select-Object -First 1
        if ($detectedRuntime) {
            $WslRuntimeInstallerPath = $detectedRuntime.FullName
            Write-Host "Detected bundled WSL runtime installer: $WslRuntimeInstallerPath"
        }
    }

    $runtimeArgs = @()
    if ($WslRuntimeInstallerPath -ne "") {
        $runtimeArgs += @("-InstallerPath", $WslRuntimeInstallerPath)
    }
    Invoke-CheckedScript -ScriptPath (Join-Path $windowsDir "install_wsl_runtime.ps1") -ScriptArgs (, $runtimeArgs)
}

if (-not $SkipImport) {
    if (-not (Test-Path -LiteralPath $RootfsPath)) {
        throw "Rootfs not found: $RootfsPath"
    }
    $importArgs = @(
        "-RootfsPath", $RootfsPath,
        "-InstallRoot", $InstallRoot,
        "-PoCDistroName", $PoCDistroName
    )
    if ($Phase2) {
        $importArgs += "-Phase2"
    }
    Invoke-CheckedScript -ScriptPath (Join-Path $windowsDir "import_distros.ps1") -ScriptArgs (, $importArgs)
}

if (-not $SkipBootstrap) {
    $bootstrapScriptWindowsPath = Join-Path $linuxDir "bootstrap\bootstrap_common.sh"
    if (-not (Test-Path -LiteralPath $bootstrapScriptWindowsPath)) {
        throw "Bootstrap script not found: $bootstrapScriptWindowsPath"
    }

    $bootstrapScriptWslPath = "/mnt/" + $bootstrapScriptWindowsPath.Substring(0,1).ToLower() + $bootstrapScriptWindowsPath.Substring(2).Replace("\","/")
    Write-Host "Running Phase1 bootstrap in distro '$PoCDistroName'..."
    $bootstrapArgs = @(
        "-d", $PoCDistroName,
        "--",
        "bash", $bootstrapScriptWslPath,
        "--hostname", $PoCHostname,
        "--username", $PoCUser,
        "--password", $PoCPassword,
        "--auth-mode", $BootstrapAuthMode,
        "--enable-ssh",
        "--minimize"
    )
    if (-not [string]::IsNullOrWhiteSpace($BootstrapPackagePath)) {
        $bootstrapArgs += @("--packages-path", $BootstrapPackagePath)
    }
    wsl @bootstrapArgs
}

if (-not $SkipPortProxy) {
    $portProxyArgs = @(
        "-DistroName", $PoCDistroName,
        "-ListenPort", "2201",
        "-TargetPort", "22"
    )
    Invoke-CheckedScript -ScriptPath (Join-Path $windowsDir "configure_portproxy.ps1") -ScriptArgs (, $portProxyArgs)
}

Write-Host ""
Write-Host "Installation flow completed."
Write-Host "Next: Run .\fakefarm\validate_ssh.ps1 -InventoryPath .\fakefarm\inventory.json"
