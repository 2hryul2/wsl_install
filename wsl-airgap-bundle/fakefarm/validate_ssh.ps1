[CmdletBinding()]
param(
    [string]$InventoryPath = ".\inventory.json",
    [string]$Phase = "phase1",
    [int]$TimeoutSeconds = 5
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

if (-not (Test-Path -LiteralPath $InventoryPath)) {
    throw "Inventory file not found: $InventoryPath"
}

$inventory = Get-Content -LiteralPath $InventoryPath -Raw | ConvertFrom-Json
$nodes = $inventory.$Phase
if (-not $nodes) {
    throw "No nodes found for phase '$Phase'."
}

foreach ($node in $nodes) {
    $host = $node.host
    $port = [int]$node.port
    $name = $node.name
    $endpoint = "{0}:{1}" -f $host, $port
    Write-Host ("Checking TCP endpoint: {0} ({1})" -f $name, $endpoint)
    $ok = Test-NetConnection -ComputerName $host -Port $port -InformationLevel Quiet -WarningAction SilentlyContinue
    if (-not $ok) {
        throw ("Port check failed for {0} ({1})" -f $name, $endpoint)
    }
}

Write-Host "TCP validation passed for phase '$Phase'."
Write-Host "Optional manual test: ssh <user>@127.0.0.1 -p <port>"
