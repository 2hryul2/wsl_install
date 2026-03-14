# Asset Manifest

Generated on: 2026-03-14

## Downloaded assets

1. WSL runtime installer
- Source: `https://api.github.com/repos/microsoft/WSL/releases/latest`
- Resolved download: `https://github.com/microsoft/WSL/releases/download/2.6.3/wsl.2.6.3.0.x64.msi`
- Local path: `windows/runtime/wsl.2.6.3.0.x64.msi`
- SHA256: `562c79aba6ce9b6e9170f069d31e3717f10d76dd8bfbee39b07eae0ca4a02ca0`

2. Ubuntu Jammy WSL rootfs
- Source: `https://cloud-images.ubuntu.com/wsl/jammy/current/ubuntu-jammy-wsl-amd64-ubuntu22.04lts.rootfs.tar.gz`
- Local path: `linux/ubuntu-rootfs.tar.gz`
- SHA256: `1483cc5c1dce13064f774834cbffdff226559fd522a67a381a8ea77d63fb4109`
- Check reference file: `linux/SHA256SUMS`

3. Ubuntu SHA256 list
- Source: `https://cloud-images.ubuntu.com/wsl/jammy/current/SHA256SUMS`
- Local path: `linux/SHA256SUMS`

4. Base offline packages for Phase 1
- Source page: `https://packages.ubuntu.com/jammy/amd64/<package>/download`
- Local directory: `linux/packages/`
- Files:
  - `openssh-server_8.9p1-3ubuntu0.14_amd64.deb`  
    SHA256: `91829d487daf9d88e91800bb9b2db885b5900d45ed7ebc8f6b241b49988e3038`
  - `sudo_1.9.9-1ubuntu2.6_amd64.deb`  
    SHA256: `a6f151b3cee2dc09afc625330a7156d4c61ebb80aad9d447abb8806d26c428f2`
  - `net-tools_1.60+git20181103.0eebece-1ubuntu5.4_amd64.deb`  
    SHA256: `c91b28875fad3ee9345cc2f3d6f9b24e19208571f34fae19b4097b92af9aef0c`
  - `vim_8.2.3995-1ubuntu2.24_amd64.deb`  
    SHA256: `d368290012d1c55566db665e71e6982473a2b2fc0368de55087bf0c999591695`

## Notes

- This manifest records file identity at packaging time.
- If you replace assets, regenerate SHA256 values before distribution.
- The included `.deb` files are base packages. Depending on rootfs composition, additional dependencies may still be required for fully offline installation.
