# Wii SD Homebrew Guide (macOS, large FAT32 SD, offline cIOS, WiiFlow)

This repository documents a complete, reproducible path from a stock **original Wii** to an SD-based WiiFlow library, including the problems encountered while using large SDXC media (the same FAT32/MBR method applies to 128 GB and 256 GB cards):

- formatting a card larger than 32 GB as full-capacity FAT32 with an MBR partition map on macOS;
- installing the Homebrew Channel, BootMii, a NAND backup, and Priiloader;
- preparing d2x cIOS for an offline Wii when network initialization fails;
- merging WiiFlow Lite into an existing card without deleting exploit or recovery files;
- converting personal disc backups from RVZ to ISO to split-capable WBFS;
- naming the WBFS folders by six-character game ID;
- installing WiiFlow cover art and rebuilding its cache;
- auditing a card without modifying it.

This is a field report plus automation, not a replacement for the maintained [Wii Hacks Guide](https://wii.hacks.guide/). Read the maintained guide before changing system software.

## Scope and legal boundary

Use this material only with a console you own and backups made from discs you own. This repository intentionally contains no Nintendo IOS/WAD files, games, DLC, console keys, NAND backups, LetterBomb bundles, or other copyrighted/proprietary payloads. It does not explain bypassing DLC licenses.

**This guide targets an original Wii. It is not a vWii (Wii U) or Wii mini guide.** Installing files intended for a different console type can brick the system.

## Which path should I follow?

For a new setup in 2026, use the current upstream path:

1. [Format and validate the storage](docs/01-format-128gb-fat32-macos.md).
2. [Install Homebrew Channel, BootMii, back up NAND, and install Priiloader](docs/02-homebrew-and-recovery.md).
3. [Install current d2x cIOS, online or offline](docs/03-d2x-cios-offline.md).
4. [Install and verify WiiFlow Lite](docs/04-wiiflow-sd-setup.md).
5. [Dump and convert your own games](docs/05-rvz-iso-wbfs.md).
6. [Add covers and troubleshoot](docs/06-covers-and-troubleshooting.md).

If documenting or repairing the exact system used for this field report, read [Tested findings and deviations](docs/FINDINGS.md). That Wii succeeded with `d2x-v11-beta1`, base 56 in slot 249 and base 57 in slot 250. The maintained 2026 guide now recommends `d2x-v11-beta3` in slots 248–251, so the old two-slot result is recorded but is not presented as the current universal recommendation.

## Repository map

```text
.
├── README.md
├── CONTRIBUTING.md
├── LICENSE
├── docs/
│   ├── 01-format-128gb-fat32-macos.md
│   ├── 02-homebrew-and-recovery.md
│   ├── 03-d2x-cios-offline.md
│   ├── 04-wiiflow-sd-setup.md
│   ├── 05-rvz-iso-wbfs.md
│   ├── 06-covers-and-troubleshooting.md
│   ├── FINDINGS.md
│   └── images/
│       ├── dolphin-download-macos-universal.png
│       ├── wit-download-macos-universal.png
│       └── README.md
├── examples/
│   └── sd-layout.txt
└── scripts/
    ├── check-sd.sh
    ├── convert-iso-to-wbfs.sh
    ├── fetch-wiiflow-covers.sh
    ├── format-fat32-macos.sh
    └── install-wiiflow-macos.sh
```

The live card audit is recorded in [`examples/observed-sd-layout.txt`](examples/observed-sd-layout.txt). It is sanitized and intentionally omits console-private data.

## Safety principles used throughout

1. Back up the card before formatting or reorganizing it.
2. Install BootMii and create a NAND backup before cIOS or channel modifications.
3. Install Priiloader for additional brick protection.
4. Never install Wii U/vWii or Wii mini IOS files on an original Wii.
5. Never use a WAD manager to install the clean IOS WADs used as d2x source material.
6. Merge `apps` folders; never replace the whole existing `apps` directory.
7. Keep original disc dumps until converted files have been verified and launched.
8. Never commit personal NAND, keys, MAC addresses, games, WADs, or DLC to Git.

## Quick read-only audit

With the SD mounted, run:

```bash
./scripts/check-sd.sh "/Volumes/wii storage"
```

The audit does not write to the card. It reports filesystem information, expected recovery/homebrew paths, WBFS naming problems, leftover ISO/RVZ files, split-game parts, and missing covers.

## Sources

- [Wii Hacks Guide: Get Started](https://wii.hacks.guide/get-started.html)
- [Wii Hacks Guide: LetterBomb](https://wii.hacks.guide/letterbomb.html)
- [Wii Hacks Guide: Homebrew Channel and BootMii](https://wii.hacks.guide/hbc.html)
- [Wii Hacks Guide: Priiloader](https://wii.hacks.guide/priiloader.html)
- [Wii Hacks Guide: cIOS](https://wii.hacks.guide/cios.html)
- [Wii Hacks Guide: Wii Backup Loaders](https://wii.hacks.guide/wii-loaders.html)
- [Wii Hacks Guide: Dumping discs](https://wii.hacks.guide/dump-games.html)
- [Hacks Guide Wiki: Formatting an SD card on Mac](https://wiki.hacks.guide/wiki/Formatting_an_SD_card/Mac/en)
- [WiiFlow Lite releases](https://github.com/Fledge68/WiiFlow_Lite/releases)
- [Dolphin Emulator](https://dolphin-emu.org/)
- [Wiimms ISO Tools: `wit COPY`](https://wit.wiimm.de/wit/cmd-copy.html)
- [GameTDB Wii artwork](https://www.gametdb.com/Wii)

## License and contributions

The repository is MIT licensed and provided without warranty. Contributions should preserve the safety checks and cite primary/upstream sources. Do not submit copyrighted console or game files; see [CONTRIBUTING.md](CONTRIBUTING.md).
