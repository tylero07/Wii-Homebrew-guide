#!/bin/bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  fetch-wiiflow-covers.sh --sd /Volumes/WII_SD [--overwrite] [GAMEID ...]

With no GAMEID arguments, IDs are discovered from wbfs/**/GAMEID.wbfs.
Downloads US full covers from GameTDB into wiiflow/boxcovers.
EOF
}

sd_root=""
overwrite="no"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --sd) sd_root="$2"; shift 2 ;;
    --overwrite) overwrite="yes"; shift ;;
    -h|--help) usage; exit 0 ;;
    --) shift; break ;;
    -*) echo "Unknown option: $1" >&2; usage; exit 2 ;;
    *) break ;;
  esac
done

[ -n "$sd_root" ] || { usage; exit 2; }
[ -d "$sd_root/wbfs" ] || { echo "wbfs directory missing under: $sd_root" >&2; exit 1; }
command -v curl >/dev/null || { echo "curl is required." >&2; exit 1; }

cover_dir="$sd_root/wiiflow/boxcovers"
mkdir -p "$cover_dir"

if [ "$#" -gt 0 ]; then
  ids="$(printf '%s\n' "$@")"
else
  ids="$(find "$sd_root/wbfs" -type f -iname '*.wbfs' ! -name '._*' -print | while IFS= read -r f; do basename "$f" .wbfs; done | tr '[:lower:]' '[:upper:]' | sort -u)"
fi

[ -n "$ids" ] || { echo "No game IDs found." >&2; exit 1; }

printf '%s\n' "$ids" | while IFS= read -r game_id; do
  printf '%s' "$game_id" | grep -Eq '^[A-Z0-9]{6}$' || {
    echo "Skipping invalid game ID: $game_id" >&2
    continue
  }

  destination="$cover_dir/$game_id.png"
  if [ -f "$destination" ] && [ "$overwrite" != "yes" ]; then
    echo "Keeping existing cover: $destination"
    continue
  fi

  temporary="$(mktemp "$cover_dir/.${game_id}.XXXXXX")"
  url="https://art.gametdb.com/wii/coverfull/US/$game_id.png"
  echo "Downloading $game_id from GameTDB"
  if curl --fail --location --silent --show-error "$url" --output "$temporary" && file "$temporary" | grep -q 'PNG image data'; then
    mv "$temporary" "$destination"
  else
    rm -f "$temporary"
    echo "Cover unavailable or invalid for $game_id" >&2
  fi
done

echo "Cover pass complete. Reload WiiFlow's cache after safely ejecting the card."
