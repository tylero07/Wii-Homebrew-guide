#!/bin/bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  install-wiiflow-macos.sh --source /path/to/extracted-package --target /Volumes/WII_SD [--apply]

The source must contain apps/wiiflow/boot.dol and a top-level wiiflow directory.
Without --apply, the script prints a preview and writes nothing.
EOF
}

source_dir=""
target_dir=""
apply="no"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --source) source_dir="$2"; shift 2 ;;
    --target) target_dir="$2"; shift 2 ;;
    --apply) apply="yes"; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; usage; exit 2 ;;
  esac
done

[ -n "$source_dir" ] && [ -n "$target_dir" ] || { usage; exit 2; }
[ -f "$source_dir/apps/wiiflow/boot.dol" ] || { echo "Source WiiFlow boot.dol missing." >&2; exit 1; }
[ -d "$source_dir/wiiflow" ] || { echo "Source top-level wiiflow directory missing." >&2; exit 1; }
[ -d "$target_dir" ] || { echo "Target mount does not exist." >&2; exit 1; }
[ -d "$target_dir/apps" ] || { echo "Target apps directory missing; verify the SD mount." >&2; exit 1; }

echo "Source app:  $source_dir/apps/wiiflow"
echo "Source data: $source_dir/wiiflow"
echo "Target app:  $target_dir/apps/wiiflow"
echo "Target data: $target_dir/wiiflow"
echo "Target games:$target_dir/wbfs"
echo
echo "Existing sibling apps will not be deleted. Matching WiiFlow files may be updated."

if [ "$apply" != "yes" ]; then
  echo "Preview only. Re-run with --apply to perform the merge."
  exit 0
fi

command -v ditto >/dev/null || { echo "macOS ditto is required." >&2; exit 1; }
/usr/bin/ditto "$source_dir/apps/wiiflow" "$target_dir/apps/wiiflow"
/usr/bin/ditto "$source_dir/wiiflow" "$target_dir/wiiflow"
/bin/mkdir -p "$target_dir/wbfs"

[ -f "$target_dir/apps/wiiflow/boot.dol" ] || { echo "Copy completed but boot.dol verification failed." >&2; exit 1; }

source_hash="$(shasum -a 256 "$source_dir/apps/wiiflow/boot.dol" | awk '{print $1}')"
target_hash="$(shasum -a 256 "$target_dir/apps/wiiflow/boot.dol" | awk '{print $1}')"
[ "$source_hash" = "$target_hash" ] || { echo "boot.dol checksum mismatch." >&2; exit 1; }

echo "WiiFlow merge completed and boot.dol checksum verified."
