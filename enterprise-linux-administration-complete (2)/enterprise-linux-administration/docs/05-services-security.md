# 05 - systemd, firewalld, and SELinux

## Objective

Manage a service and apply host-level security without disabling SELinux.

## systemd service practice

Inspect the SSH service:

```bash
systemctl status sshd
systemctl is-enabled sshd
systemctl is-active sshd
```

View recent service logs:

```bash
sudo journalctl -u sshd --since "30 minutes ago"
```

Useful service operations:

```bash
sudo systemctl start sshd
sudo systemctl stop sshd
sudo systemctl restart sshd
sudo systemctl enable sshd
sudo systemctl disable sshd
```

Do not stop SSH while relying on it for remote access.

## firewalld

Check the service and active zone:

```bash
sudo systemctl enable --now firewalld
sudo firewall-cmd --state
sudo firewall-cmd --get-active-zones
sudo firewall-cmd --list-all
```

Allow SSH permanently:

```bash
sudo firewall-cmd --add-service=ssh --permanent
sudo firewall-cmd --reload
sudo firewall-cmd --list-services
```

Only add services needed for the lab. The NFS section documents the additional NFS-related rules.

## SELinux

Check current mode:

```bash
getenforce
sestatus
```

The expected secure state for this lab is `Enforcing`.

Inspect labels:

```bash
ls -Zd /srv /data
ls -Z /etc/ssh/sshd_config
```

Restore default labels if a file or directory has an incorrect default context:

```bash
sudo restorecon -Rv /srv
```

For a custom path, first inspect the existing policy and context. Do not blindly apply an SELinux boolean or custom label. If you need a persistent custom file context, document the reason and use `semanage fcontext` followed by `restorecon`.

Useful investigation commands:

```bash
sudo ausearch -m AVC -ts recent
sudo journalctl -t setroubleshoot --since "30 minutes ago"
```

## Verification

- `systemctl is-active firewalld` reports `active`.
- SSH is reachable from the client.
- The firewall only allows services required by the lab.
- SELinux remains enforcing.
- Any SELinux issue is investigated and documented rather than bypassed.
