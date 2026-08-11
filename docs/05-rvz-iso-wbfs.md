# 5. Personal disc backups: RVZ → ISO → WBFS

## Formats are not interchangeable names

- **RVZ** is Dolphin's compressed archival format. WiiFlow does not load it directly.
- **ISO** is a full disc image. A single-layer Wii ISO is about 4.7 GB; a dual-layer image can be about 8.5 GB.
- **WBFS file** is a loader-friendly container that omits unused disc padding. It is not the obsolete recommendation to format an entire drive as a WBFS partition.

Renaming `.rvz` to `.iso` or `.wbfs` does not convert it.

## Preferred legal source: dump your own disc

The maintained [disc-dumping guide](https://wii.hacks.guide/dump-games.html) uses CleanRip. It can dump to FAT32 SD/USB and optionally compare checksums. Keep the clean dump until the converted copy is verified.

## Step A: RVZ to ISO with Dolphin

Wiimms ISO Tools 3.05a does not accept RVZ as an input. Dolphin does.

1. Install a current stable [Dolphin Emulator](https://dolphin-emu.org/).
2. Add the folder containing your RVZ files to Dolphin's game list.
3. Control-click/right-click a game and choose **Convert File…**.
4. Set output format to **ISO**.
5. Save to a Mac volume with sufficient free space, not directly to the FAT32 SD card.
6. Wait for conversion and confirm the ISO appears in Dolphin and can be identified.

The correct download choice on the tested Mac was **macOS (ARM/Intel Universal)**:

![Dolphin download page with the macOS ARM/Intel Universal release highlighted](images/dolphin-download-macos-universal.png)

Reason for the intermediate ISO: the tested Mac build of Dolphin could decode RVZ but did not provide WBFS output, while WIT could read ISO and write/split WBFS.

## Step B: ISO to WBFS with WIT

Download the **macOS universal (ARM/Intel)** archive from [Wiimms ISO Tools](https://wit.wiimm.de/download.html). Extract it. The repository helper does not install WIT system-wide.

The tested WIT download was the universal `x86_64 and arm64` archive:

![Wiimms ISO Tools download page showing the Mac OS universal binaries link](images/wit-download-macos-universal.png)

Example:

```bash
./scripts/convert-iso-to-wbfs.sh \
  --wit "$HOME/Downloads/wit-v3.05a-r8638-mac/bin/wit" \
  --output "$HOME/Desktop/wbfs-ready" \
  "$HOME/Desktop/wiso/My Game.iso"
```

For several files:

```bash
./scripts/convert-iso-to-wbfs.sh \
  --wit "$HOME/Downloads/wit-v3.05a-r8638-mac/bin/wit" \
  --output "$HOME/Desktop/wbfs-ready" \
  "$HOME/Desktop/wiso/"*.iso
```

The script:

1. rejects RVZ input with an explicit Dolphin instruction;
2. asks WIT for the embedded six-character ID and disc title;
3. creates `Game Title [GAMEID]/GAMEID.wbfs`;
4. enables WIT's 4 GiB splitting for FAT32;
5. leaves the source ISO untouched;
6. lists the result through WIT for verification;
7. refuses to overwrite an existing destination.

The underlying command is documented by [WIT `COPY`](https://wit.wiimm.de/wit/cmd-copy.html):

```bash
wit COPY "game.iso" "Game Title [GAMEID]/GAMEID.wbfs" --wbfs --split --progress
```

## macOS quarantine/signature issue

The tested WIT 3.05a universal archive was terminated by macOS with exit status 137. Inspection showed an invalid/internal ad-hoc signature plus download quarantine. The isolated tested fix was:

```bash
xattr -dr com.apple.quarantine "/path/to/wit-v3.05a-r8638-mac"
xattr -dr com.apple.provenance "/path/to/wit-v3.05a-r8638-mac"
codesign --force --sign - "/path/to/wit-v3.05a-r8638-mac/bin/wit"
codesign --force --sign - "/path/to/wit-v3.05a-r8638-mac/bin/wwt"
```

Only do this for the archive you deliberately downloaded from the official WIT site. Removing quarantine weakens a macOS safety boundary; inspect the source, archive origin, and hashes first. Prefer a newer properly signed release if one becomes available.

## Copy and verify

Copy the complete game folder into `SD:/wbfs`. For a split title, copy both `.wbfs` and `.wbf1`. Then:

1. run `scripts/check-sd.sh` against the mounted card;
2. safely eject;
3. launch WiiFlow;
4. select **Reload Cache**;
5. launch the game;
6. only after a successful test consider removing duplicate RVZ/ISO copies from the SD card.

Do not store RVZ or full ISO files in `SD:/wbfs`; WiiFlow will not use RVZ, and a FAT32 volume cannot hold an individual file larger than 4 GiB.
