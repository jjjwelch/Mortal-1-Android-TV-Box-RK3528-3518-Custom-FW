# DDR (LPDDR3) speed work

## Stock DDR init (from `stock_backup/first_8MB_loader.img`)
- The IDB v2 (`RKNS`) block is at sector 64 and repeated at 1088/2112/3136/4160 (5 identical copies).
  - image0 is the DDR init (61,440 bytes, `DDR 56f70fd2ad … fwver: v1.11`, built 2025-09-03).
  - image1 is the SPL (258,048 bytes).
  - Each image has its sha256 stored in its entry. The header's sha256 (over the first 0x600 bytes) is stored at 0x600.
- The stock DDR init is readable with rkbin's `ddrbin_tool.py rk3528 -g` (full dump in `stock_ddr_v1.11_params.txt`).
- **The vendor lowered LPDDR3 from Rockchip's default of 1056 MHz to `lp3_freq=780`.** The DFS points are 324/528/780. The board also has its own drive strength/ODT values (ddr3 CA 28 Ω, CLK 50 Ω, ODT 60 Ω, `lp3_odten_freq_mhz=1000`).
- Public rkbin `rk3528_ddr_1056MHz_v1.14.bin` defaults to LPDDR3 at 1056 MHz with Rockchip's reference drive settings. That's beyond this chip's 933 MHz rating, and that kind of mismatch is how another XR8223518K-V1.0 owner ended up stuck on "Download boot fail. Please check DDR".

## Plan
1. Make the stock v1.11 DDR init with only `lp3_freq` changed (852 and 933 MHz). ddrbin_tool only changes the frequency and the version timestamp (11 bytes).
2. **Before touching eMMC:** build MaskROM loaders (usbplug + DDR init) and test DDR training in RAM with RKDevTool "Download Boot". This writes nothing to eMMC.
3. **Recovery loader:** a loader built from the *unchanged* stock DDR init (780 MHz) is needed for any MaskROM recovery on this board.
4. Write the new IDB at sector 64 (image0 replaced, entry sha256 and header sha256 at 0x600 updated). Then boot and run a long memory stress test. Fall back to 852 MHz or stock as needed.

## Loaders (built with rkbin `boot_merger` v1.35)
`ddr/loaders/`: rkbin usbplug v1.04 + the stock v1.11 DDR init (lp3 780, 852 or 933 MHz) + the stock SPL. See `SHA256SUMS`.
- `MiniLoader_RK3528_lp3_780MHz.bin` is the **recovery loader**: the unchanged stock DDR init, for MASKROM use on this board.
- **Validation:** `idblock_lp3_780MHz.img` (the IDB that boot_merger creates from the stock DDR + SPL) is **byte-identical** to the stock IDB at sector 64. The 852 and 933 MHz idblocks differ by 75 bytes (11 bytes of DDR params, the image0 sha256 and the header sha256).

## Step 2: DDR training test in RAM (no eMMC writes)
In MASKROM, use RKDevTool → **Advanced Function** → Boot → select loader → **Download**. *Not* the Download Image tab's Loader row, which writes the loader to eMMC. Do 780 first (it proves the method), then 852, then 933. Power-cycle between tests. The eMMC isn't touched, so a normal power-up boots as before.

### Step 2 result
All three loaders (780, 852, 933) report **Download Boot success** in MASKROM. DDR training passes at 933 MHz. That's necessary but not sufficient for stability.

## Step 3: flash and stress test
- `scripts/ddr_flash.sh` (run on the box as root through `tv_ddr_flash_<freq>.bat`) writes the idblock **only to the first IDB copy** (sector 64). It checks the file sha256 and reports the current and backup copies, then does a readback check. The other 4 copies stay stock.
- `scripts/ddr_test.sh start|status|stop` runs `memtester 380M 10` detached on the box and reports the DDR frequency, temperature, loops completed and failures.
- **Recovery:** MASKROM → RKDevTool with `MiniLoader_RK3528_lp3_780MHz.bin`, then write `idblock_lp3_780MHz.img` at 0x40. Or, if the box still boots, run `tv_ddr_flash_780.bat`.

### Step 3 result: PASS at 928 MHz
- `idblock_lp3_933MHz.img` was written to sector 64 over ADB and the **box booted**.
- The kernel DMC now offers **324 / 528 / 780 / 928 MHz** and runs at 928 MHz (the PLL's nearest point to the requested 933 MHz).
- `memtester 380M 10` started at 19:06 with MemAvailable at 519 MB, SoC at 45.5 °C.
- **memtester 380M × 10 loops: all 10 completed, 0 failures** (all 17 tests ok on every loop). It finished in about 1 h. The SoC was at 55.5 °C at the end.
- **Decision:** keep LPDDR3 at 928 MHz. IDB copies 2–5 (sectors 1088/2112/3136/4160) stay stock at 780 MHz as untouched fallbacks.
