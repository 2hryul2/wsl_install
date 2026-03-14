[CmdletBinding()]
param(
    [string]$DistroName = "UbuntuLab",
    [int]$ListenPort = 2201,
    [int]$TargetPort = 22
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

function Get-WslIp {
    param([string]$Name)
    $ip = wsl -d $Name -- sh -lc "hostname -I | cut -d' ' -f1"
    $ip = ($ip | Out-String).Trim()
    if ([string]::IsNullOrWhiteSpace($ip)) {
        throw "Could not get IP for distro: $Name"
    }
    return $ip
}

$targetIp = Get-WslIp -Name $DistroName
$listenEndpoint = "127.0.0.1:{0}" -f $ListenPort
$targetEndpoint = "{0}:{1}" -f $targetIp, $TargetPort
Write-Host ("Configuring portproxy: {0} -> {1}" -f $listenEndpoint, $targetEndpoint)

netsh interface portproxy delete v4tov4 listenport=$ListenPort listenaddress=127.0.0.1 | Out-Null
netsh interface portproxy add v4tov4 listenport=$ListenPort listenaddress=127.0.0.1 connectport=$TargetPort connectaddress=$targetIp | Out-Host

try {
    New-NetFirewallRule -DisplayName "WSL Airgap SSH $ListenPort" `
        -Direction Inbound `
        -Protocol TCP `
        -LocalPort $ListenPort `
        -Action Allow `
        -Profile Any `
        -ErrorAction Stop | Out-Null
} catch {
    # Ignore if rule already exists or cannot be added in current policy.
}

Write-Host "Portproxy configuration completed."
