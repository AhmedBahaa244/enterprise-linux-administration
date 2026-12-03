#!/usr/bin/env bash
# Print a basic system report for the Linux administration lab.

set -u

section() {
    printf '\n===== %s =====\n' "$1"
}

section "Hostname"
hostnamectl --static 2>/dev/null || hostname

section "Operating system"
if [[ -r /etc/os-release ]]; then
    grep -E '^(NAME|VERSION)=' /etc/os-release || true
fi

section "Uptime"
uptime

section "IP addresses"
ip -br address 2>/dev/null || true

section "Disks and filesystems"
lsblk -o NAME,SIZE,FSTYPE,TYPE,MOUNTPOINTS 2>/dev/null || true
df -hT

section "Failed systemd units"
systemctl --failed --no-pager 2>/dev/null || true

section "SELinux"
if command -v getenforce >/dev/null 2>&1; then
    getenforce
else
    echo "SELinux tools are not installed."
fi

section "firewalld"
if command -v firewall-cmd >/dev/null 2>&1; then
    sudo firewall-cmd --state 2>/dev/null || true
else
    echo "firewalld tools are not installed."
fi
