# Firmware build helpers (run on the PC next to custom_build.py)

The shared PC folder gives bad copies with `shutil.copyfile` (sendfile), and a file read straight after
being written can still show its old content, so these use plain chunked I/O and the `v*` scripts
verify without writing.

- `cp.py src dst`: plain copy, prints sha256.
- `asm.py stock work out` (env `IN` = folder with custom_build.py): writes built product/system/vendor
  images into `out` (a copy of the stock super).
- `bdiff.py old new outdir`: 4 KiB block diff for an in-place update (`super_blocks.bin`, `super_runs.txt`).
- `ap.py image patch`: applies a kit patch in place.
- `vpatch.py stock patch`: sha256 of stock + kit patch, without writing.
- `vupdate.py image updatedir`: sha256 of an image + in-place update blocks, without writing.
