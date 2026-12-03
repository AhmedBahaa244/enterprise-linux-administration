# 08 - Troubleshooting guide

Use a consistent process instead of changing several settings at once.

## General method

1. Describe the expected behaviour.
2. Capture the exact error message.
3. Check service status and recent logs.
4. Check network, permissions, storage, and security controls as relevant.
5. Make one change at a time.
6. Repeat the original test.
7. Record the cause, fix, and verification.

## Useful commands

### Service does not start

```bash
systemctl status <service>
sudo journalctl -u <service> -b --no-pager
systemctl is-enabled <service>
```

### Disk or mount problem

```bash
lsblk -f
findmnt
df -hT
sudo blkid
sudo mount -av
sudo journalctl -b | grep -i mount
```

### Network problem

```bash
ip -br address
ip route
getent hosts <hostname>
ping -c 4 <address>
ss -tulpn
```

### Firewall problem

```bash
sudo firewall-cmd --get-active-zones
sudo firewall-cmd --list-all
sudo firewall-cmd --list-services
```

### SELinux denial

```bash
getenforce
sudo ausearch -m AVC -ts recent
ls -Z <path>
```

Do not disable SELinux or stop the firewall simply to make a test pass. Identify the specific control blocking the operation and make the smallest justified change.

## Incident record

Use `troubleshooting-log.md` to record real issues encountered in your own lab.
