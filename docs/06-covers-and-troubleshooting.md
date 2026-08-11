# 6. WiiFlow covers and troubleshooting

## Cover filenames are game IDs

WiiFlow does not match cover art by the human-readable folder name. It uses the embedded six-character disc ID.

Full wraparound covers belong at:

```text
SD:/wiiflow/boxcovers/GAMEID.png
```

Example:

```text
SD:/wiiflow/boxcovers/RMCE01.png
```

The tested covers were GameTDB full covers at 512×340 pixels. WiiFlow can download artwork itself through **Settings → Download Covers and Banners**, as documented by the [maintained loader guide](https://wii.hacks.guide/wii-loaders.html).

For an offline/manual Mac workflow:

```bash
./scripts/fetch-wiiflow-covers.sh --sd "/Volumes/WII_SD"
```

The script scans `SD:/wbfs`, extracts six-character IDs from valid `.wbfs` filenames, and downloads the corresponding US full cover from [GameTDB](https://www.gametdb.com/Wii). Existing covers are preserved unless `--overwrite` is supplied.

After copying covers, use **Home → Reload Cache** or restart WiiFlow. A question-mark box with a visible game title normally means the game was found but its art is absent or cached.

## Troubleshooting matrix

### Homebrew app does not appear

Check:

```text
SD:/apps/AppName/boot.dol
```

Avoid `Apps1`, uppercase backup folders, or nested `apps/apps` layouts.

### WiiFlow launches but says no games found

Check:

- `SD:/wbfs` exists;
- the file is WBFS, not RVZ;
- the directory is `Title [GAMEID]`;
- the file is `GAMEID.wbfs`;
- split continuation parts remain beside the first file;
- use Home → Reload Cache.

### Covers remain question marks

Check:

- `SD:/wiiflow/boxcovers/GAMEID.png` exists;
- `GAMEID` exactly matches the WBFS disc ID;
- the PNG is valid, not an HTML error page saved as `.png`;
- reload WiiFlow's cache.

### d2x says `net_init failed`

Prepare the clean IOS WAD inputs on a computer and place the exact filenames at the SD root. See [the offline cIOS chapter](03-d2x-cios-offline.md). Do not repeatedly retry the network path.

### Slot map is red

The map is a result, not the underlying diagnosis. Photograph or record the error line and numeric return code shown during installation before dismissing it.

### Rock Band USB instruments fail

The maintained loader guide calls out USB dongles in Rock Band as a case that may need a different cIOS. In WiiFlow, select the game, open the gear menu, choose cIOS, and test a current installed alternative (commonly the base57 slot) before changing global settings. Save only the per-game choice.

### Brawl or another large game is split

That is expected on FAT32. Keep:

```text
GAMEID.wbfs
GAMEID.wbf1
```

in the same folder. Do not concatenate or rename them manually.

### Files beginning with `._`

They are AppleDouble metadata created by macOS, not games. They usually do not prevent loading, but they clutter listings. Do not confuse them with real `.wbfs` files. The audit script identifies them. If cleaning a card, make a backup and use a standard macOS metadata cleanup method only after confirming the target volume.

## DLC limitation

Wii Shop purchases ended in 2019. Harmonix states Wii Rock Band DLC cannot be redownloaded through the closed Wii shop path. Previously installed licensed content is tied to the originating Wii/account data. This repository does not provide WAD/DLC piracy or license-bypass instructions. Physical Track Pack discs can be dumped and launched as separate owned games.
