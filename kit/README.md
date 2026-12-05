# Build-it-yourself kit

This kit turns the backup of **your own** Mortal T1 into the custom firmware. It only contains our changes:
- `patches/`: block patches. `super.m1patch` is 11 KB of removals and edits. `boot.m1patch` is the re-packed GPL kernel with the RAM fix.
- `files/`: the memory loaders and the partition table.

It doesn't contain Google's apps or the box maker's software. Those come from your own box.

| File | What it does |
|---|---|
| `1_backup_box.bat` | Copies your box's original software into `stock_backup\` (needs Network debugging on). |
| `2_build_firmware.bat` | Checks your backup, applies the patches, checks the result is identical to the tested firmware, and makes `MortalT1_CustomFW_v1.11\`. |
| `build_firmware.py` | The builder (Python 3, standard library only). |

**Safety checks:**
- If your `boot.img` or `super.img` differ from the stock build the kit was made from, it stops without building anything.
- If your box's original memory setup differs from ours, it uses the original-speed (780 MHz) loader instead of the faster one.

The full beginner's guide is in the main [README](../README.md).
