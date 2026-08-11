# 3. d2x cIOS, including a completely offline install

## What cIOS is doing

The Wii runs games and services through IOS modules. A d2x custom IOS is installed into normally unused/stub slots so loaders can access SD/USB storage and provide game compatibility. The clean Nintendo IOS WADs are **inputs** from which the installer builds cIOS; they are not installed directly with a WAD manager in this workflow.

## Current recommendation versus the tested result

As of August 2026, the maintained [Wii cIOS guide](https://wii.hacks.guide/cios.html) specifies `d2x-v11-beta3` and four slots:

| Slot | Base | Revision | Purpose |
|---:|---:|---:|---|
| 248 | 38 | 65535 | Additional compatibility |
| 249 | 56 | 65535 | Common/default loader base |
| 250 | 57 | 65535 | Alternate compatibility and USB peripherals |
| 251 | 58 | 65535 | Additional compatibility |

The field-report Wii was completed earlier using `d2x-v11-beta1` in only 249/base56 and 250/base57. That explains the observed success, but new users should follow the current maintained guide instead of freezing the older recipe in time.

## Online install

If the Wii has compatible internet access:

1. Merge the current d2x installer package's `apps` folder into the SD root.
2. Launch `SD:/apps/d2x-cios-installer/boot.dol` through Homebrew Channel.
3. Configure and install each current slot exactly as listed above.
4. A warning that a stub or existing cIOS in the chosen slot will be overwritten is expected only when that exact slot is the intended target.
5. Verify each installed slot turns green before continuing.

Do not fill arbitrary slots and do not touch BootMii's IOS slot.

## Why offline preparation was necessary in the field report

The Wii displayed `net_init failed` and both 249 and 250 ended red. The final red/green slot map was not a useful error log; it only showed success/failure. The working diagnosis was that the installer could not obtain the clean base IOS files through the Wii's old network stack.

The reliable response is not repeated blind retries. Prepare the exact clean IOS WAD inputs on a modern computer, put them at the SD root, then run the same installer offline.

## Current offline preparation

Use [NUSGet](https://github.com/NinjaCheetah/NUSGet) as directed by the maintained cIOS guide. For an original Wii, the current guide requests:

| Clean IOS | Version | Required root filename |
|---|---:|---|
| IOS38 | 4123 | `IOS38-64-v4123.wad` |
| IOS56 | 5661 | `IOS56-64-v5661.wad` |
| IOS57 | 5918 | `IOS57-64-v5918.wad` |
| IOS58 | 6175 | `IOS58-64-v6175.wad` |

In NUSGet, select the original **Wii** platform and follow the maintained guide's choices. Do not substitute the vWii versions. Ensure the final files are named exactly as above and place them directly on the root of the same SD/USB device that contains the installer.

Expected structure:

```text
SD:/
├── apps/
│   └── d2x-cios-installer/
│       ├── boot.dol
│       ├── meta.xml
│       └── d2x-v11-beta3/
├── IOS38-64-v4123.wad
├── IOS56-64-v5661.wad
├── IOS57-64-v5918.wad
└── IOS58-64-v6175.wad
```

Do **not** commit or redistribute those WADs. Do **not** install them directly through a WAD manager. The d2x installer reads them as source material.

## Install offline

1. Unlock the physical SD write-protect switch.
2. Insert the card and launch d2x cIOS Installer from lowercase `SD:/apps`, not an accidental backup such as `SD:/Apps1`.
3. Install 248/base38, 249/base56, 250/base57, and 251/base58 using the current d2x version and revision `65535`.
4. Confirm each intended slot reports success/green.
5. Exit with `B`.
6. After all four slots are verified, the maintained guide permits deleting the clean source WADs from the card. Keep them out of Git regardless.

## Field-report offline layout

The tested card initially contained NUS-style extracted directories:

```text
SD:/0000000100000038/5661/
SD:/0000000100000039/5918/
```

They contained `cetk`, TMD/content data, and corresponding WADs. The decisive compatibility fix was making the complete files available at the SD root with the installer-compatible names:

```text
SD:/IOS56-64-v5661.wad
SD:/IOS57-64-v5918.wad
```

That card then successfully installed the tested beta1 249/56 and 250/57 combination. Preserve this as a historical finding, not as a reason to omit the current 248/251 installs on a new setup.

## Error interpretation

- `net_init failed`, `tcp_connect timeout`, or host lookup failures: prepare the offline WAD inputs.
- Red slot after installation: record the exact earlier error line or return code; the color alone is not a diagnosis.
- Desired d2x version absent: verify the package directory and `ciosmaps.xml`, and unlock the SD card.
- Installer visible only under `Apps1`: move/merge the valid app to lowercase `apps`; Homebrew Channel normally scans `apps`.
- Warning about a stub in the selected target slot: expected when intentionally replacing that slot, but verify every chosen value before pressing install.
- Any vWii/Wii mini label on an original Wii: stop. Do not install it.
