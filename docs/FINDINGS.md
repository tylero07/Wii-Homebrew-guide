# Tested findings and deviations

This file separates direct observations from general recommendations.

## Environment observed

- Original Wii, not vWii.
- Homebrew Channel was already functional.
- Installer initially ran under IOS58 v6176.
- The card was initially described as 128 GB. The final live audit mounted it as 238 GiB usable and macOS identified it as a nominal 256 GB SDXC card. This discrepancy is recorded rather than silently normalized.
- Card volume name during the session: `wii storage`.
- WiiFlow Lite package tested: v5.6.2.
- WIT package tested: v3.05a r8638 universal ARM/Intel for macOS.
- Dolphin stable build could play and convert the RVZ inputs to ISO.

## d2x sequence actually observed

1. An old installer screen initially offered d2x v6/base37/slot249/revision21006. It was not installed.
2. The card contained `d2x-v11-beta1` and matching installer files.
3. Target settings selected were 249/base56/revision65535 and 250/base57/revision65535.
4. Both installs initially failed and the slot map showed red.
5. The useful error was `net_init failed`; the final map itself did not explain the cause.
6. Read-only card inspection found:
   - `apps/d2x-cios-installer/boot.dol`;
   - a `d2x-v11-beta1` module directory;
   - matching `ciosmaps.xml`;
   - NUS-style IOS56 v5661 data under `0000000100000038/5661`;
   - NUS-style IOS57 v5918 data under `0000000100000039/5918`;
   - a duplicate installer under `Apps1`, which Homebrew Channel normally ignored.
7. Complete root-level files named `IOS56-64-v5661.wad` and `IOS57-64-v5918.wad` made the intended offline inputs visible to the installer.
8. The beta1 249/56 and 250/57 installs then succeeded.

## Important 2026 deviation

The current maintained guide now specifies d2x v11 beta3 and four slots: 248/base38, 249/base56, 250/base57, and 251/base58. Therefore:

- the beta1/two-slot configuration is a reproducible historical result for this Wii;
- it should not be copied as the current default for a new Wii;
- a working older Wii should not be blindly changed without a NAND backup and a reason;
- new installations should follow the current upstream guide.

## WiiFlow observations

- Merging the package's `apps/wiiflow` and top-level `wiiflow` folders preserved the existing d2x app.
- `apps/wiiflow/boot.dol` was byte-for-byte identical to the downloaded source after copying.
- WiiFlow launched successfully and initially reported no games in `wbfs`, confirming the loader and scan path worked.
- A valid `wbfs/Title [ID]/ID.wbfs` made the game visible.
- Missing full covers appeared as question-mark boxes even though the game title was detected.
- Full 512×340 GameTDB images named `ID.png` under `wiiflow/boxcovers` fixed the expected art layout; a cache reload may still be required.

## Conversion observations

- WIT 3.05a rejected RVZ as the wrong file type.
- Dolphin converted RVZ to ISO successfully.
- WIT converted ISO to scrubbed WBFS and extracted the correct embedded ID/title.
- `--split` produced `.wbfs` plus `.wbf1` for a FAT32-incompatible large single file (tested with Super Smash Bros. Brawl).
- The original ISO remained intact.
- WIT's downloaded universal executable was killed with status 137 until quarantine/provenance were removed and the selected executable was locally ad-hoc signed. This is a macOS compatibility observation, not permission to bypass checks on arbitrary binaries.

## Final read-only card audit

The SD card was inserted before finalization. A read-only audit found:

- mounted as an `msdos` filesystem at `/Volumes/wii storage`;
- approximately 238 GiB total, 32 GiB used, and 206 GiB available;
- `apps/wiiflow/boot.dol`, the WiiFlow data directory, `wbfs`, and `bootmii` present;
- seven correctly named WBFS games;
- one correctly split game containing `.wbfs` and `.wbf1`;
- all seven matching full cover PNGs under `wiiflow/boxcovers`;
- the beta1 d2x installer package and root IOS56/IOS57 offline WAD inputs still present;
- NUS-style IOS38, IOS56, IOS57, and IOS58 source directories present;
- two leftover RVZ files under `wbfs`, which WiiFlow cannot use;
- `Apps1`, AppleDouble metadata, `nand.bin`, and `keys.bin` present.

The audit did not modify or delete anything. The NAND and keys must remain private. The two RVZ files are redundant only after their conversions have been tested; deletion is intentionally left to the owner.

Re-run the audit with:

```bash
./scripts/check-sd.sh "/Volumes/wii storage"
```

Review output for private filenames or identifiers before publishing it.
