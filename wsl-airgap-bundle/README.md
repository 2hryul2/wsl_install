# WSL Airgap Bundle (Phase 1 First)

This bundle starts with a one-Ubuntu PoC and keeps disk usage low.

## Directory summary

- `windows/`: WSL prerequisites, runtime install, distro import, and portproxy scripts
- `linux/`: offline assets, bootstrap scripts, and scenario scripts
- `fakefarm/`: inventory and connectivity validation scripts
- `install.ps1`: end-to-end installer entry point

## Included offline assets

Already included in this bundle:

1. `windows/runtime/wsl.2.6.3.0.x64.msi`
2. `linux/ubuntu-rootfs.tar.gz`
3. `linux/SHA256SUMS`
4. `linux/packages/*.deb` base package set (`openssh-server`, `sudo`, `net-tools`, `vim`)

## Optional offline assets

Place required assets before running:

1. `linux/packages/*.deb` (optional for PoC, but needed for offline package install)
2. Optional replacement WSL runtime installer (`.msi` or `.msixbundle`) and pass via `-WslRuntimeInstallerPath`

## Phase 1 quick start (minimal assets)

Run in elevated PowerShell:

```powershell
Set-Location D:\source\wsl_install\wsl-airgap-bundle
.\install.ps1 -PoCPassword "ChangeThisNow!"
```

If runtime is preinstalled:

```powershell
.\install.ps1 -SkipRuntimeInstall -PoCPassword "ChangeThisNow!"
```

Validate endpoint:

```powershell
.\fakefarm\validate_ssh.ps1 -InventoryPath .\fakefarm\inventory.json -Phase phase1
```

Manual SSH test:

```powershell
ssh labadmin@127.0.0.1 -p 2201
```

## Current package note

`linux/packages` includes base packages. If the target rootfs misses additional dependencies, add the missing `.deb` files to the same directory and rerun bootstrap.
