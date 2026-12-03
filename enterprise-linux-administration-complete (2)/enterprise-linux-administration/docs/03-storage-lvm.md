# 03 - Storage, LVM, XFS, and persistent mounts

## Objective

Use the server's additional virtual disk to create an LVM logical volume and mount it persistently at `/data`.

> WARNING: Disk commands can destroy data. Perform this only in the disposable VM. Never assume the extra disk is `/dev/sdb`; identify it first.

## Identify the extra disk

```bash
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
sudo fdisk -l
```

Compare the output with the VM disk sizes. In this example only, the extra disk is `/dev/sdb`. Replace it if your output shows a different device.

## Create an LVM physical volume and volume group

The following example uses the entire extra disk:

```bash
sudo pvcreate /dev/sdb
sudo vgcreate vg_data /dev/sdb
sudo lvcreate -n lv_shared -L 6G vg_data
```

Verify:

```bash
sudo pvs
sudo vgs
sudo lvs
```

## Create an XFS filesystem

```bash
sudo mkfs.xfs /dev/vg_data/lv_shared
```

This formats the logical volume. Confirm the target device carefully before running it.

## Mount the filesystem

```bash
sudo mkdir -p /data
sudo mount /dev/vg_data/lv_shared /data
findmnt /data
df -hT /data
```

## Configure persistent mounting

Get the filesystem UUID:

```bash
sudo blkid /dev/vg_data/lv_shared
```

Back up `/etc/fstab`:

```bash
sudo cp -a /etc/fstab /etc/fstab.bak.$(date +%F)
```

Add an entry using the UUID returned on your own VM:

```text
UUID=<your-filesystem-uuid>  /data  xfs  defaults  0  0
```

Test the file before rebooting:

```bash
sudo umount /data
sudo mount -a
findmnt /data
```

If `mount -a` reports an error, fix `/etc/fstab` before rebooting.

## LVM extension practice (optional)

If the volume group has free space, extend the logical volume:

```bash
sudo lvextend -L +1G /dev/vg_data/lv_shared
sudo xfs_growfs /data
df -hT /data
```

XFS can grow while mounted, but it cannot be shrunk with the normal XFS tools.

## Verification

Capture your own output from:

```bash
lsblk
sudo pvs
sudo vgs
sudo lvs
findmnt /data
df -hT /data
```
