#!/bin/bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  convert-iso-to-wbfs.sh --wit /path/to/wit --output /path/to/output game.iso [more.iso ...]

Inputs must be ISO/WDF/WIA/WBFS types supported by WIT. RVZ must first be
converted to ISO with Dolphin. Existing destinations are never overwritten.
EOF
}

wit_bin=""
output_dir=""

while [ "$#" -gt 0 ]; do
  case "$1" in
    --wit) wit_bin="$2"; shift 2 ;;
    --output) output_dir="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    --) shift; break ;;
    -*) echo "Unknown option: $1" >&2; usage; exit 2 ;;
    *) break ;;
  esac
done

[ -n "$wit_bin" ] && [ -n "$output_dir" ] && [ "$#" -gt 0 ] || { usage; exit 2; }
[ -x "$wit_bin" ] || { echo "WIT executable not found or not executable: $wit_bin" >&2; exit 1; }
mkdir -p "$output_dir"

for image in "$@"; do
  [ -f "$image" ] || { echo "Input not found: $image" >&2; exit 1; }
  case "${image##*.}" in
    rvz|RVZ)
      echo "RVZ is not supported by this WIT build: $image" >&2
      echo "Convert RVZ to ISO with Dolphin first." >&2
      exit 1
      ;;
  esac

  game_id="$("$wit_bin" ID6 "$image" | tr -d '[:space:]' | tr '[:lower:]' '[:upper:]')"
  printf '%s' "$game_id" | grep -Eq '^[A-Z0-9]{6}$' || {
    echo "Could not determine a valid six-character ID for: $image" >&2
    exit 1
  }

  disc_name="$("$wit_bin" LIST --sections "$image" | sed -n 's/^name=//p' | head -1)"
  [ -n "$disc_name" ] || disc_name="$game_id"
  safe_name="$(printf '%s' "$disc_name" | tr '/:' '__' | sed 's/[[:cntrl:]]//g; s/[[:space:]][[:space:]]*/ /g; s/^ *//; s/ *$//')"
  game_dir="$output_dir/$safe_name [$game_id]"
  destination="$game_dir/$game_id.wbfs"

  if [ -e "$destination" ] || [ -e "$game_dir/$game_id.wbf1" ]; then
    echo "Refusing to overwrite existing destination: $game_dir" >&2
    exit 1
  fi

  mkdir -p "$game_dir"
  echo "Converting: $image"
  echo "       ID: $game_id"
  echo "   Output: $destination"
  "$wit_bin" COPY "$image" "$destination" --wbfs --split --progress
  "$wit_bin" LIST "$destination"
done

echo "All conversions completed. Original input files were preserved."
