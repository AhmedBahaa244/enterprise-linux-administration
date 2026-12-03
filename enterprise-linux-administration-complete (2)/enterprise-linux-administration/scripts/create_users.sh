#!/usr/bin/env bash
# Create local users listed one per line in a text file.
# Blank lines and lines starting with # are ignored.
# Usage: sudo ./create_users.sh sample-data/users-to-create.txt

set -Eeuo pipefail

if [[ $EUID -ne 0 ]]; then
    echo "Please run this script with sudo." >&2
    exit 1
fi

if [[ $# -ne 1 || ! -f "$1" ]]; then
    echo "Usage: sudo $0 USER_LIST_FILE" >&2
    exit 1
fi

while IFS= read -r username || [[ -n "$username" ]]; do
    username=${username%%#*}
    username=$(printf '%s' "$username" | xargs)

    [[ -z "$username" ]] && continue

    if [[ ! "$username" =~ ^[a-z_][a-z0-9_-]*[$]?$ ]]; then
        echo "Skipping invalid username: $username" >&2
        continue
    fi

    if id "$username" >/dev/null 2>&1; then
        echo "Already exists: $username"
    else
        useradd --create-home --shell /bin/bash "$username"
        echo "Created user: $username"
    fi
done < "$1"
