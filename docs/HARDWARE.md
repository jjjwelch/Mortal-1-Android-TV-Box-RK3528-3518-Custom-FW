# Hardware (read off the board, 2026-11-29)

| Part | Marking | What it is |
|---|---|---|
| Main board | `XR8223518K-V1.0` | Board code. The same board appears in an Armbian forum thread (topic 54442, "RK3518-D4-V1.0"), where flashing a mismatched loader gave "Download boot fail. Please check DDR." That board could still enter MASKROM, but no fix was posted. |
| SoC | `RK3518 NBATAX301 2610 R10G392 000` | Rockchip RK3518 (cut-down RK3528A), date code 2610 = 2026 week 10. 4× Cortex-A53 at 1.416 GHz, Mali-450 MP2 at 800 MHz. |
| Memory + storage | SK hynix `H9TQ64AAETAC`, `UAKUM 816A ZS684 2MJDJJ01QAB` | **eMCP**: 64 Gb (8 GB) eMMC plus LPDDR3 DRAM in one package. Speed code **U = 1866 Mbps (933 MHz)**. Date code **816 = 2018 week 16**, old stock in a 2026 box. Runs at 780 MHz (vendor DDR init v1.11), about 150 MHz under its rating. 1.5 GB usable. |
| Wi-Fi / BT | `AIC8800D40 2614-2 HFP0915 FA034B6541` | AICSemi AIC8800D40, Wi-Fi 6 (1T1R) plus Bluetooth (kernel driver `aic8800_fdrv`/`aic8800_bsp`), date code 2026 week 14. |

## Notes
- The DT model string `rk3518-evb1-ddr4-v10` and the DT DMC OPPs (up to 1056 MHz) come from Rockchip's DDR4 reference design. The real memory is LPDDR3, so the realistic DDR ceiling is the chip's rated 933 MHz.
- A DDR speed change means rebuilding the idbloader's DDR init (the stock one is encoded/scrambled; no readable `ddrbin_param` table). A bad DDR init stops the box before U-Boot, so recovery needs **MASKROM** (the MASKROM pads on this board aren't identified yet). This hasn't been attempted.
- The verified stock dump (`stock_backup/`, including `first_8MB_loader.img` with the matching DDR init) may help other owners of this board. It's kept private because the stock `super` contains the vendor malware.
