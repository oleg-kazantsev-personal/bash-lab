#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

die() { echo "Error: $*" >&2; exit 1; }
log() { echo "• $*"; }

usage() {
  cat <<'EOF'
Usage:
  renamer.sh --dir DIR --prefix PREFIX --out-dir OUTDIR

Example:
  renamer.sh --dir ~/Downloads --prefix Gemini_Generated_Image_ --out-dir ~/Pictures/Gemini
EOF
}

DIR=""
PREFIX=""
OUT_DIR=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dir) DIR="${2:-}"; shift 2 ;;
    --prefix) PREFIX="${2:-}"; shift 2 ;;
    --out-dir) OUT_DIR="${2:-}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) die "Unknown argument: $1" ;;
  esac
done

[[ -n "$DIR" ]] || die "--dir is required"
[[ -n "$PREFIX" ]] || die "--prefix is required"
[[ -n "$OUT_DIR" ]] || die "--out-dir is required"

[[ -d "$DIR" ]] || die "Directory not found: $DIR"
mkdir -p "$OUT_DIR"

latest_file="$(
  ls -1t "$DIR"/"${PREFIX}"*.png 2>/dev/null | head -n 1 || true
)"

[[ -n "$latest_file" ]] || die "No files found: ${DIR}/${PREFIX}*.png"

base_name="$(basename "$latest_file")"
log "Latest: $base_name"

# If you want to rename based on a number in a prompt file later, we'll add that in Session 2.
# For now: keep name but move it (or add a timestamp suffix).
dest="$OUT_DIR/$base_name"

if [[ -e "$dest" ]]; then
  die "Destination already exists: $dest"
fi

mv -- "$latest_file" "$dest"
log "Moved to: $dest"