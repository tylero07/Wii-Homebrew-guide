# Screenshot inventory

## Included and reviewed

| File | What it demonstrates | Privacy review |
|---|---|---|
| `dolphin-download-macos-universal.png` | Selecting Dolphin's stable macOS ARM/Intel Universal build | No MAC address, console ID, account, or local filename visible |
| `wit-download-macos-universal.png` | Selecting WIT's Mac universal x86_64/arm64 archive | No MAC address, console ID, account, or local filename visible |

These screenshots were captured during the tested workflow on 2026-08-09.

## Referenced-chat photos not recoverable from the cached export

The original d2x conversation contained several attached photos, but the available chat export exposes only placeholders rather than image bytes or local paths. They are not fabricated or replaced with lookalikes.

If the originals are reattached, suggested sanitized filenames and placements are:

| Suggested filename | Expected subject | Place in |
|---|---|---|
| `d2x-old-v6-settings.jpg` | Old d2x v6/base37/slot249 screen that should not be installed | `docs/03-d2x-cios-offline.md` |
| `d2x-slot-map-before-install.jpg` | Stub slots before the intended install | `docs/03-d2x-cios-offline.md` |
| `d2x-failed-red-slots.jpg` | Red 249/250 result map | `docs/03-d2x-cios-offline.md` |
| `d2x-success-green-slots.jpg` | Successful intended-slot result, if photographed | `docs/03-d2x-cios-offline.md` |
| `wiiflow-package-layout.png` | Extracted WiiFlow package with top-level `apps` and `wiiflow` | `docs/04-wiiflow-sd-setup.md` |
| `wiiflow-no-games.jpg` | WiiFlow's empty `wbfs` result | `docs/04-wiiflow-sd-setup.md` |
| `wiiflow-missing-covers.jpg` | Detected game with question-mark cover boxes | `docs/06-covers-and-troubleshooting.md` |

## Redaction rules before publication

Before committing any replacement image:

1. Remove or blur the Wii MAC address.
2. Remove console serial numbers, keys, NAND identifiers, account names, and personal paths.
3. Crop unrelated desktop applications, notifications, and browser profile details.
4. Do not show URLs or filenames that identify unauthorized game/DLC sources.
5. Keep the relevant installer values and exact error text readable.
6. Record whether an image is a direct photo, a screenshot, or a recreated diagram. Never present a recreation as a direct observation.
