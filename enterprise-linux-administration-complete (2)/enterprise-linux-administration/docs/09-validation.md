# 09 - Final validation

Run these checks after completing the lab. Save your own output in the evidence folder.

## Host and OS

```bash
hostnamectl
cat /etc/os-release
uptime
```

## Users and permissions

```bash
id ahmedlab
getent group linuxadmins
sudo visudo -c
ls -ld /srv/team
getfacl /srv/team
```

## Storage

```bash
lsblk -f
sudo pvs
sudo vgs
sudo lvs
findmnt /data
df -hT
```

## Network and SSH

```bash
ip -br address
ip route
getent hosts linux-server01
systemctl is-active sshd
```

From the client, connect to the server and verify that authentication works.

## Security

```bash
getenforce
sudo firewall-cmd --state
sudo firewall-cmd --list-all
```

## NFS and AutoFS

```bash
# On the server
sudo exportfs -v
systemctl is-active nfs-server

# On the client
systemctl is-active autofs
ls -la /mnt/nfs/shared
findmnt /mnt/nfs/shared
```

## Reboot test

Reboot each VM when you have console access. Confirm:

- The hostname is correct.
- The network is available.
- The intended services start.
- `/data` is mounted.
- AutoFS works when the NFS path is accessed.

## Completion rule

Only mark a section as completed when the relevant command checks pass and the actual expected behaviour has been tested.
