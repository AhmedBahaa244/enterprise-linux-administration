#!/usr/bin/env bash
# Create a timestamped tar.gz archive of a directory.
# Usage: ./backup_directory.sh SOURCE_DIR BACKUP_DIR

set -Eeuo pipefail

if [[ $# -ne 2 ]]; then
    echo "Usage: $0 SOURCE_DIR BACKUP_DIR" >&2
    exit 1
fi

source_dir=$(realpath "$1")
backup_dir=$2

if [[ ! -d "$source_dir" ]]; then
    echo "Error: source directory does not exist: $source_dir" >&2
    exit 1
fi

mkdir -p "$backup_dir"
backup_dir=$(realpath "$backup_dir")

if [[ "$backup_dir" == "$source_dir" || "$backup_dir" == "$source_dir/"* ]]; then
    echo "Error: backup directory must not be inside the source directory." >&2
    exit 1
fi

timestamp=$(date +%Y%m%d-%H%M%S)
source_name=$(basename "$source_dir")
archive="$backup_dir/${source_name}-${timestamp}.tar.gz"

tar -czpf "$archive" -C "$(dirname "$source_dir")" "$source_name"

echo "Backup created: $archive"
du -h "$archive"
