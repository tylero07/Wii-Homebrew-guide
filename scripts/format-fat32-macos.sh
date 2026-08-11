#!/bin/bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  format-fat32-macos.sh --disk /dev/diskN [--name WII_SD] [--erase]

Without --erase, this is a preview and makes no changes.
With --erase, the selected WHOLE EXTERNAL disk is completely erased as one
FAT32 volume using a Master Boot Record partition map.

Never use a partition such as /dev/disk5s1. Never copy an example disk number.
EOF
}

disk=""
volume_name="WII_SD"
erase="no"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --disk)
      [ "$#" -ge 2 ] || { usage; exit 2; }
      disk="$2"
      shift 2
      ;;
    --name)
      [ "$#" -ge 2 ] || { usage; exit 2; }
      volume_name="$2"
      shift 2
      ;;
    --erase)
      erase="yes"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage
      exit 2
      ;;
  esac
done

[ "$(uname -s)" = "Darwin" ] || { echo "This script is for macOS only." >&2; exit 1; }
command -v diskutil >/dev/null || { echo "diskutil is required." >&2; exit 1; }

printf '%s' "$disk" | grep -Eq '^/dev/disk[0-9]+$' || {
  echo "Refusing invalid or non-whole disk identifier: $disk" >&2
  exit 1
}

info="$(diskutil info "$disk")"
printf '%s\n' "$info"

printf '%s\n' "$info" | grep -Eq 'Whole:[[:space:]]+Yes' || {
  echo "Refusing target because it is not reported as a whole disk." >&2
  exit 1
}

if printf '%s\n' "$info" | grep -Eq 'Internal:[[:space:]]+Yes'; then
  echo "Refusing an internal disk." >&2
  exit 1
fi

if [ "$disk" = "/dev/disk0" ]; then
  echo "Refusing /dev/disk0." >&2
  exit 1
fi

echo
echo "Planned destructive command:"
printf '  diskutil eraseDisk FAT32 %q MBRFormat %q\n' "$volume_name" "$disk"
echo

if [ "$erase" != "yes" ]; then
  echo "Preview only. Re-run with --erase after verifying the physical device."
  exit 0
fi

echo "THIS WILL ERASE EVERY PARTITION AND FILE ON $disk."
printf 'Type the exact disk identifier (%s) to confirm: ' "$disk"
IFS= read -r confirmation
[ "$confirmation" = "$disk" ] || { echo "Confirmation did not match; aborting." >&2; exit 1; }

diskutil eraseDisk FAT32 "$volume_name" MBRFormat "$disk"

echo
echo "Result:"
diskutil list "$disk"
echo
echo "Formatting completed. Verify the mounted volume and run check-sd.sh before copying files."
