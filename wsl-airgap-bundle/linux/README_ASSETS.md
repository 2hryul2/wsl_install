# Linux offline assets

Place the following files in this directory before running install:

- `ubuntu-rootfs.tar.gz`
- `packages/*.deb` (only required if you want offline package installation in bootstrap)

Notes:

- Use an Ubuntu minimal rootfs for lower disk usage.
- Keep `packages/` limited to exact dependencies to stay near the 10GB PoC target.
