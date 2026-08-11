#!/bin/bash
set -u

if [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then
  echo 'Usage: check-sd.sh ["/Volumes/WII_SD"]'
  echo 'Performs a read-only audit of a mounted Wii SD card.'
  exit 0
fi

mount_path="${1:-/Volumes/wii storage}"
errors=0
warnings=0

ok() { printf 'OK: %s\n' "$1"; }
warn() { printf 'WARN: %s\n' "$1"; warnings=$((warnings + 1)); }
fail() { printf 'FAIL: %s\n' "$1"; errors=$((errors + 1)); }

if [ ! -d "$mount_path" ]; then
  echo "SD mount not found: $mount_path" >&2
  exit 2
fi

echo "Read-only Wii SD audit"
echo "Target: $mount_path"
echo

if command -v diskutil >/dev/null 2>&1; then
  echo "Filesystem information:"
  disk_info="$(diskutil info "$mount_path" 2>/dev/null)"
  if [ -n "$disk_info" ]; then
    printf '%s\n' "$disk_info" | grep -E 'Device Identifier|File System Personality|Type \(Bundle\)|Volume Name|Disk Size|Free Space|Read-Only|Writable' || true
  else
    warn "diskutil could not report partition details in this environment"
  fi
  echo
else
  warn "diskutil unavailable; filesystem/partition scheme not checked"
fi

mount_entry="$(mount | grep -F " on $mount_path " || true)"
[ -n "$mount_entry" ] && echo "Mount entry: $mount_entry"

[ -d "$mount_path/apps" ] && ok "apps directory exists" || fail "apps directory missing"
[ -f "$mount_path/apps/wiiflow/boot.dol" ] && ok "WiiFlow boot.dol exists" || fail "apps/wiiflow/boot.dol missing"
[ -d "$mount_path/wiiflow" ] && ok "WiiFlow data directory exists" || fail "wiiflow data directory missing"
[ -d "$mount_path/wbfs" ] && ok "wbfs directory exists" || fail "wbfs directory missing"

[ -d "$mount_path/bootmii" ] && ok "BootMii SD directory exists" || warn "bootmii directory not found (may be backed up elsewhere)"
[ -f "$mount_path/nand.bin" ] && warn "nand.bin is on the card; back it up privately and never commit it" || true
[ -f "$mount_path/keys.bin" ] && warn "keys.bin is on the card; back it up privately and never commit it" || true
[ -d "$mount_path/Apps1" ] && warn "Apps1 exists; Homebrew Channel normally scans lowercase apps" || true
if find "$mount_path" -maxdepth 1 -type f -iname '*.wad' -print -quit 2>/dev/null | grep -q .; then
  warn "WAD files are present at the card root; do not publish them"
fi

if find "$mount_path/wbfs" -type f \( -iname '*.rvz' -o -iname '*.iso' \) -print -quit 2>/dev/null | grep -q .; then
  warn "RVZ or ISO files exist under wbfs; WiiFlow expects WBFS files"
  find "$mount_path/wbfs" -type f \( -iname '*.rvz' -o -iname '*.iso' \) -print 2>/dev/null
fi

if find "$mount_path" -name '._*' -print -quit 2>/dev/null | grep -q .; then
  warn "AppleDouble (._*) metadata files are present"
fi

echo
echo "WBFS games:"
game_count=0
while IFS= read -r wbfs_file; do
  game_count=$((game_count + 1))
  base="$(basename "$wbfs_file" .wbfs)"
  parent="$(basename "$(dirname "$wbfs_file")")"
  id="$(printf '%s' "$base" | tr '[:lower:]' '[:upper:]')"

  if ! printf '%s' "$id" | grep -Eq '^[A-Z0-9]{6}$'; then
    warn "nonstandard WBFS filename: $wbfs_file"
    continue
  fi

  if ! printf '%s' "$parent" | grep -Fq "[$id]"; then
    warn "folder does not include [$id]: $parent"
  fi

  if [ -f "$(dirname "$wbfs_file")/$id.wbf1" ]; then
    printf '  %s (split)\n' "$id"
  else
    printf '  %s\n' "$id"
  fi

  if [ -f "$mount_path/wiiflow/boxcovers/$id.png" ]; then
    :
  else
    warn "missing full cover: wiiflow/boxcovers/$id.png"
  fi
done < <(find "$mount_path/wbfs" -type f -iname '*.wbfs' ! -name '._*' -print 2>/dev/null | sort)

[ "$game_count" -gt 0 ] || warn "no WBFS game files found"

echo
echo "Summary: $errors failure(s), $warnings warning(s), $game_count game(s)."
[ "$errors" -eq 0 ] || exit 1
exit 0
