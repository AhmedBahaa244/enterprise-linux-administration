# 06 - NFS and AutoFS

## Objective

Export a directory from the server and mount it on demand from the client.

Use the actual server address and restrict access to the private lab subnet.

## Server configuration

Install NFS utilities:

```bash
sudo dnf install -y nfs-utils
```

Create a test export directory:

```bash
sudo mkdir -p /srv/nfs/shared
sudo groupadd nfsusers
sudo chown root:nfsusers /srv/nfs/shared
sudo chmod 2770 /srv/nfs/shared
```

Edit `/etc/exports`:

```bash
sudoedit /etc/exports
```

Example only; replace the subnet with your private lab subnet:

```text
/srv/nfs/shared 192.168.56.0/24(rw,sync,root_squash)
```

Apply and inspect exports:

```bash
sudo exportfs -rav
sudo exportfs -v
```

Start the NFS service:

```bash
sudo systemctl enable --now nfs-server
sudo systemctl status nfs-server
```

For a firewalld-managed server, add the NFS service in the active zone:

```bash
sudo firewall-cmd --add-service=nfs --permanent
sudo firewall-cmd --add-service=mountd --permanent
sudo firewall-cmd --add-service=rpc-bind --permanent
sudo firewall-cmd --reload
sudo firewall-cmd --list-services
```

## Client: test a temporary mount first

Install utilities:

```bash
sudo dnf install -y nfs-utils
```

Discover exports:

```bash
showmount -e linux-server01
```

Create a mount point and mount manually:

```bash
sudo mkdir -p /mnt/nfs-test
sudo mount -t nfs linux-server01:/srv/nfs/shared /mnt/nfs-test
findmnt /mnt/nfs-test
```

Test access using an account that has appropriate permissions:

```bash
touch /mnt/nfs-test/client-test.txt
ls -l /mnt/nfs-test
```

Unmount after the manual test:

```bash
sudo umount /mnt/nfs-test
```

If access is denied, check numeric user/group IDs and directory permissions on both machines. NFS commonly relies on matching UID/GID values.

## Configure AutoFS on the client

Install and enable AutoFS:

```bash
sudo dnf install -y autofs
```

Create the mount parent:

```bash
sudo mkdir -p /- /mnt/nfs
```

Edit `/etc/auto.master.d/nfs.autofs`:

```text
/mnt/nfs  /etc/auto.nfs  --timeout=60
```

Create `/etc/auto.nfs`:

```text
shared  -fstype=nfs,rw,soft,timeo=30  linux-server01:/srv/nfs/shared
```

Start AutoFS:

```bash
sudo systemctl enable --now autofs
sudo systemctl restart autofs
systemctl status autofs
```

Trigger the mount by accessing the path:

```bash
ls -la /mnt/nfs/shared
findmnt /mnt/nfs/shared
```

AutoFS mounts the share when the path is accessed and can unmount it after the configured idle timeout.

## Verification

- The server lists the export with `exportfs -v`.
- The client can discover the export.
- A manual mount works before AutoFS is configured.
- AutoFS mounts the share when `/mnt/nfs/shared` is accessed.
- Access permissions behave as expected.
