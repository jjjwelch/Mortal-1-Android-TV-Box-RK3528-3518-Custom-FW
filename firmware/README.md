# Firmware v1.0 (single update.img)

| Image | Source | sha256 |
|---|---|---|
| MiniLoaderAll.bin | `ddr/loaders/MiniLoader_RK3528_lp3_933MHz.bin` (stock DDR v1.11 @ 928 MHz + stock SPL) | 6ffe2965… |
| uboot, dtbo, vbmeta, recovery | stock dump | as in `stock_sha256` |
| misc | stock dump: Rockchip `boot-recovery` / `--wipe_all` at 0x4000, so the first boot factory-resets | 485628a1… |
| boot | `boot_memfix_v3.img` (kernel RAM fakes removed, header id fixed) | fa15e4c7… |
| super | `super_custom_v3.img` (malware removed, launchers removed, CPU and GPU at performance) | 07d9cffe… |

**Deliberately not included:**
- `security`: Rockchip secure storage (`SSKR`), specific to each device.
- `baseparameter`: per-box display settings.
- `backup`: empty.
- `trust`: empty.
- `cache`, `metadata`, `userdata`: reformatted by the wipe.

The partition table (`parameter.txt`) is taken from the stock GPT.
