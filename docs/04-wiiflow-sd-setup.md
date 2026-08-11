# 4. WiiFlow Lite on the same SD card

WiiFlow Lite is a good fit for an SD-only library. The maintained [backup-loader guide](https://wii.hacks.guide/wii-loaders.html) explicitly states that WiiFlow Lite fully supports loading Wii games from SD.

## Download and merge

1. Download the current WiiFlow Lite package from the [project releases](https://github.com/Fledge68/WiiFlow_Lite/releases) or the maintained guide's Open Shop Channel link.
2. Extract it. A normal package has two top-level directories:

```text
wiiflow-package/
├── apps/
│   └── wiiflow/
│       ├── boot.dol
│       ├── meta.xml
│       └── icon.png
└── wiiflow/
    ├── languages/
    ├── themes_lite/
    └── ...
```

3. Merge `apps/wiiflow` into the card's existing `apps` directory.
4. Merge the top-level `wiiflow` data directory into `SD:/wiiflow`.
5. Create `SD:/wbfs`.

Never replace the entire existing `apps` directory; that can discard d2x, Priiloader, CleanRip, or other homebrew.

The guarded Mac helper previews the operation by default:

```bash
./scripts/install-wiiflow-macos.sh \
  --source "$HOME/Downloads/wiiflow_package" \
  --target "/Volumes/WII_SD"
```

Add `--apply` only after reviewing the displayed source and target.

## Required result

```text
SD:/
├── apps/
│   ├── d2x-cios-installer/
│   ├── priiloader/
│   └── wiiflow/
│       ├── boot.dol
│       ├── meta.xml
│       └── icon.png
├── wiiflow/
│   ├── boxcovers/
│   ├── cache/
│   ├── languages/
│   ├── settings/
│   └── themes_lite/
└── wbfs/
```

The critical executable check is:

```text
SD:/apps/wiiflow/boot.dol
```

## First launch

1. Safely eject the SD card.
2. Insert it in the Wii's front SD slot.
3. Open Homebrew Channel.
4. Launch WiiFlow Lite.
5. An empty library or “no games found in wbfs” is expected before a valid game is added; it proves WiiFlow reached the library scan stage.

WiiFlow defaults to SD-only mounting in current upstream documentation. If using both SD and USB, review **Settings → Startup Settings → Mount SD Only**.

## Adding games

Each game must use its six-character disc ID:

```text
SD:/wbfs/Game Title [GAMEID]/GAMEID.wbfs
```

Example:

```text
SD:/wbfs/Mario Kart Wii [RMCE01]/RMCE01.wbfs
```

For a FAT32 game larger than 4 GiB, keep the parts together:

```text
SD:/wbfs/Game Title [GAMEID]/
├── GAMEID.wbfs
└── GAMEID.wbf1
```

Do not rename `.wbf1` to `.wbfs`; it is the continuation of the first part.

After adding or renaming games, open WiiFlow's Home menu and select **Reload Cache**.
