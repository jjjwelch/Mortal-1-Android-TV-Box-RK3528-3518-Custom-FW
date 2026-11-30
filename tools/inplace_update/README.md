# In-place update v1.0 → v1.3 (for a box already running this firmware)

Updates a running box without RKDevTool and without wiping it: writes the new `boot.img` and only the
4 KB blocks of `super` that differ between v1.0 (`07d9cffe…`) and v1.3 (`460a08ff…`), as root with `dd`.
It checks the current images first and verifies both partitions afterwards, then reboots.

The block data (`super_blocks.bin`, `super_runs.txt`: start block, count, offset in the blob) is made
from the two images on the PC and contains Google/vendor code, so it is not in this repo.
