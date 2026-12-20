#!/usr/bin/env bash

# Backup Journey Script

set -euo pipefail
usage() {
    echo "Usage: $(basename "$0") [-h]"
    echo "Creates a dated copy of the project root."
}
if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
    usage
    exit 0
elif [[ $# -gt 0 ]]; then
    usage >&2
    exit 1
fi

# Creates a dated copy of the project root, one level above this script.

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
SOURCE_DIR="$(dirname -- "$SCRIPT_DIR")"
BACKUP_ROOT="${BACKUP_ROOT:-${HOME:?HOME must be set}/backups}"
BACKUP_DIR="$BACKUP_ROOT/backup_$(date +%Y%m%d_%H%M%S)"

echo "Last Updated:"
git -C "$SOURCE_DIR" log -1 --format="%cd" --date=format:"%Y-%m-%d %H:%M:%S"
git -C "$SOURCE_DIR" log -1 --format="%cr"

mkdir -p "$BACKUP_ROOT"
mkdir "$BACKUP_DIR"
cp -a "$SOURCE_DIR/." "$BACKUP_DIR/"

# Backup names contain sortable timestamps, so older backups sort first.
shopt -s nullglob
BACKUPS=("$BACKUP_ROOT"/backup_*)
BACKUP_DIRS=()
for backup in "${BACKUPS[@]}"; do
    [[ -d "$backup" ]] && BACKUP_DIRS+=("$backup")
done

echo "Backup created at: $BACKUP_DIR"

if ((${#BACKUP_DIRS[@]} > 3)); then
    echo "Removing old backups..."
    for ((i = 0; i < ${#BACKUP_DIRS[@]} - 3; i++)); do
        rm -rf -- "${BACKUP_DIRS[$i]}"
    done
fi


