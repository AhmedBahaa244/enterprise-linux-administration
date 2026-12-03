#!/usr/bin/env bash
# Run basic, read-only checks on the current machine.

set -u

check_command() {
    local label=$1
    shift
    printf '%-28s' "$label"
    if "$@" >/dev/null 2>&1; then
        echo "OK"
    else
        echo "Check needed"
    fi
}

echo "Linux administration lab checks"
echo "Host: $(hostname)"
echo

check_command "Hostname configured" hostnamectl --static
check_command "Network tools available" ip -br address
check_command "systemd available" systemctl --version
check_command "SELinux tools available" getenforce
check_command "firewalld tools available" firewall-cmd --state
check_command "LVM tools available" lvs
check_command "NFS tools available" exportfs --version
check_command "AutoFS service known" systemctl status autofs

echo
echo "A 'Check needed' result does not always mean failure; some tools may not be installed or configured yet."
