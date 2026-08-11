# 1. Formatting a 128 GB SD card as full-capacity FAT32 on macOS

## Why the ordinary format often fails

An SDXC card (64 GB and larger) normally ships as exFAT. Wii homebrew has much better compatibility with **FAT32**, and loaders expect a normal filesystem rather than a WBFS-formatted partition. A second problem is the partition map: an SD card may be GPT even after its visible volume is erased. For the most compatible layout, erase the **physical card**, use **Master Boot Record (MBR)**, and create one FAT32 volume spanning the card.

The important “trick” is selecting the device, not the indented volume, in Disk Utility. Erasing only the volume can leave the wrong partition map behind. The maintained [Mac formatting guide](https://wiki.hacks.guide/wiki/Formatting_an_SD_card/Mac/en) likewise says to enable **Show All Devices**, select the physical card, choose **MS-DOS (FAT)**, and choose **Master Boot Record**.

## Before erasing

Formatting destroys every file on the selected device.

1. Copy the entire card to a backup folder.
2. Confirm the backup contains hidden and ordinary files.
3. Keep `nand.bin`, `keys.bin`, and BootMii files in at least two private locations. Never publish them.
4. Disconnect unrelated removable drives to reduce the chance of selecting the wrong device.

## Supported method: Disk Utility

1. Insert the SD card.
2. Open **Disk Utility**.
3. Choose **View → Show All Devices**.
4. Select the top-level physical SD device, not its indented volume.
5. Click **Erase**.
6. Set a short name such as `WII_SD`.
7. Choose **MS-DOS (FAT)** or **MS-DOS (FAT32)**.
8. Choose **Master Boot Record** for Scheme.
9. Erase and wait for completion.
10. In Finder, confirm the reported free capacity is close to the marketed capacity. A 128 GB card normally appears around 119 GiB because drive manufacturers and operating systems use different units.

This uses the whole card. Do not create a 32 GB partition merely because FAT32 is absent from some Windows format dialogs.

## Reproducible command-line method

First list disks:

```bash
diskutil list external physical
```

Identify the whole external device, for example `/dev/disk5`. Never copy that example blindly. Then preview the repository's guarded formatter:

```bash
./scripts/format-fat32-macos.sh --disk /dev/disk5 --name WII_SD
```

The script does nothing without `--erase`. After inspecting the preview, run:

```bash
./scripts/format-fat32-macos.sh --disk /dev/disk5 --name WII_SD --erase
```

It calls the macOS equivalent of:

```bash
diskutil eraseDisk FAT32 WII_SD MBRFormat /dev/disk5
```

The safeguards refuse non-whole identifiers, internal disks, and ambiguous targets. You must type the selected disk identifier again before erasure.

`diskutil` chooses the FAT allocation geometry automatically; this script does not claim to force a particular cluster size. The audited WiiFlow SD setup loaded games successfully with the macOS-created filesystem. If troubleshooting a USB device with USB Loader GX, note that the maintained loader guide specifically recommends FAT32, MBR, and 32 KiB clusters for that USB use case.

## LetterBomb and cards over 32 GB

This needs an explicit distinction:

- WiiFlow and modern homebrew can use a large FAT32 SD card. During the final audit, the inserted field-report card mounted as 238 GiB usable, identifying it as a nominal 256 GB SDXC card—not 128 GB as initially described. The formatting method is the same for a 128 GB card.
- The maintained [LetterBomb instructions](https://wii.hacks.guide/letterbomb.html) still specify a FAT32 SD card **32 GB or smaller** for the exploit stage.

The lowest-risk path is therefore:

1. Use a known-good 2–32 GB FAT32 SD card for LetterBomb, HackMii, BootMii, and the first NAND backup.
2. Format the 128 GB card as one FAT32/MBR volume.
3. Copy the complete small-card contents to the large card after Homebrew Channel is installed.
4. Test Homebrew Channel and BootMii files before making further changes.

The field-report Wii happened to work with a large SDXC card formatted for the loader, but that does not override the exploit guide's compatibility requirement. Treat a one-card SDXC LetterBomb attempt as hardware-dependent, not guaranteed.

## Verification

With the card mounted:

```bash
./scripts/check-sd.sh "/Volumes/WII_SD"
```

Manual checks:

```bash
diskutil info "/Volumes/WII_SD"
diskutil list
```

Look for:

- FAT32 / MS-DOS filesystem;
- MBR/FDisk partition scheme on the parent disk;
- one data partition using essentially the whole card;
- correct writable capacity;
- no unexpected additional partitions.

## Card integrity

A counterfeit or failing card may report 128 GB but overwrite old data after only part of that capacity is used. Test a new card before trusting it. The maintained guide recommends [F3XSwift on macOS](https://wiki.hacks.guide/wiki/Checking_SD_card_integrity/Mac). The destructive write/read test requires backing up and reformatting the card first.
