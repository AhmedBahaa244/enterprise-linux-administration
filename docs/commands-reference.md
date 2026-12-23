# Commands reference

Every command the guides use, grouped by area, with a link to the section that
explains it. The guides are the explanation; this page is for looking one up.

Paths, hostnames and addresses come from the lab: `linux-server01`
(`192.168.56.10`), `linux-client01` (`192.168.56.20`), the group `linuxadmins`,
the users `ahmedlab` and `testuser`, the volume group `vg_data`, the logical
volume `lv_shared`, `/data` on the server, and `/srv/nfs/shared` exported to the
client. Change them in the guides if your own lab uses different ones.

## Host and packages

| Command | What it does | Guide |
| --- | --- | --- |
| `hostnamectl` | shows the hostname and the OS release | [01](01-lab-setup.md#record-the-environment) |
| `sudo hostnamectl set-hostname linux-server01` | sets the hostname on the server | [01](01-lab-setup.md#initial-configuration) |
| `cat /etc/os-release` | the distribution and version | [01](01-lab-setup.md#record-the-environment) |
| `sudo dnf update -y` | updates every installed package | [01](01-lab-setup.md#initial-configuration) |
| `sudo dnf install -y vim nano bash-completion lsof tree tar gzip chrony bind-utils iproute net-tools policycoreutils-python-utils` | the package baseline both machines get | [01](01-lab-setup.md#initial-configuration) |
| `sudo systemctl enable --now chronyd` | starts time sync and enables it at boot | [01](01-lab-setup.md#initial-configuration) |
| `chronyc tracking` | whether the clock is synced, and to what | [01](01-lab-setup.md#initial-configuration) |
| `timedatectl` | timezone, clock and sync state in one screen | [01](01-lab-setup.md#initial-configuration) |
| `lsblk` | block devices and their mountpoints | [01](01-lab-setup.md#record-the-environment) |
| `free -h` | memory in human units | [01](01-lab-setup.md#record-the-environment) |

## Users, groups and permissions

| Command | What it does | Guide |
| --- | --- | --- |
| `sudo groupadd linuxadmins` | creates the admin group | [02](02-users-permissions.md#create-a-group-and-users) |
| `sudo useradd -m -s /bin/bash ahmedlab` | creates a user with a home directory and bash | [02](02-users-permissions.md#create-a-group-and-users) |
| `sudo usermod -aG linuxadmins ahmedlab` | adds the user to the group without removing the others | [02](02-users-permissions.md#create-a-group-and-users) |
| `sudo passwd ahmedlab` | sets the user's password | [02](02-users-permissions.md#create-a-group-and-users) |
| `id ahmedlab` | the user's uid, gid and group list | [02](02-users-permissions.md#create-a-group-and-users) |
| `getent group linuxadmins` | the group entry and its members | [02](02-users-permissions.md#create-a-group-and-users) |
| `sudo visudo -f /etc/sudoers.d/linuxadmins` | edits a sudoers drop-in with syntax checking | [02](02-users-permissions.md#configure-sudo-for-the-admin-group) |
| `sudo chmod 0440 /etc/sudoers.d/linuxadmins` | the mode sudoers requires | [02](02-users-permissions.md#configure-sudo-for-the-admin-group) |
| `sudo visudo -c` | checks every sudoers file for syntax errors | [02](02-users-permissions.md#configure-sudo-for-the-admin-group) |
| `sudo -l -U ahmedlab` | what that user may run through sudo | [02](02-users-permissions.md#configure-sudo-for-the-admin-group) |
| `sudo mkdir -p /srv/team` | creates the shared directory | [02](02-users-permissions.md#create-a-shared-directory) |
| `sudo chown root:linuxadmins /srv/team` | gives the group ownership | [02](02-users-permissions.md#create-a-shared-directory) |
| `sudo chmod 2770 /srv/team` | group read and write plus the setgid bit, so new files stay in the group | [02](02-users-permissions.md#create-a-shared-directory) |
| `sudo -u ahmedlab touch /srv/team/admin-note.txt` | proves the permission by acting as the user | [02](02-users-permissions.md#create-a-shared-directory) |
| `sudo setfacl -m u:testuser:rx /srv/team` | gives one user access without touching the group | [02](02-users-permissions.md#acl-practice) |
| `getfacl /srv/team` | shows the ACL entries | [02](02-users-permissions.md#acl-practice) |
| `sudo setfacl -x u:testuser /srv/team` | removes that entry again | [02](02-users-permissions.md#acl-practice) |

## Storage

| Command | What it does | Guide |
| --- | --- | --- |
| `lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS` | finds the second disk and shows what is already on it | [03](03-storage-lvm.md#identify-the-extra-disk) |
| `sudo fdisk -l` | the partition table of every disk | [03](03-storage-lvm.md#identify-the-extra-disk) |
| `sudo pvcreate /dev/sdb` | marks the disk as an LVM physical volume | [03](03-storage-lvm.md#create-an-lvm-physical-volume-and-volume-group) |
| `sudo vgcreate vg_data /dev/sdb` | creates the volume group on it | [03](03-storage-lvm.md#create-an-lvm-physical-volume-and-volume-group) |
| `sudo lvcreate -n lv_shared -L 6G vg_data` | creates a 6G logical volume | [03](03-storage-lvm.md#create-an-lvm-physical-volume-and-volume-group) |
| `sudo pvs`, `sudo vgs`, `sudo lvs` | the three layers: physical volume, group, logical volume | [03](03-storage-lvm.md#verification) |
| `sudo mkfs.xfs /dev/vg_data/lv_shared` | puts XFS on the logical volume | [03](03-storage-lvm.md#create-an-xfs-filesystem) |
| `sudo mount /dev/vg_data/lv_shared /data` | mounts it for now | [03](03-storage-lvm.md#mount-the-filesystem) |
| `sudo blkid /dev/vg_data/lv_shared` | the filesystem UUID that `/etc/fstab` needs | [03](03-storage-lvm.md#configure-persistent-mounting) |
| `sudo mount -a` | mounts everything in `/etc/fstab`; the test for a persistent mount | [03](03-storage-lvm.md#configure-persistent-mounting) |
| `sudo lvextend -L +1G /dev/vg_data/lv_shared` | grows the logical volume | [03](03-storage-lvm.md#lvm-extension-practice-optional) |
| `sudo xfs_growfs /data` | grows the filesystem into the new space | [03](03-storage-lvm.md#lvm-extension-practice-optional) |
| `findmnt /data` | what is actually mounted where | [03](03-storage-lvm.md#verification) |
| `df -hT /data` | size, used and filesystem type | [03](03-storage-lvm.md#verification) |

## Network and SSH

| Command | What it does | Guide |
| --- | --- | --- |
| `ip -br address` | every interface and address, one line each | [04](04-networking-ssh.md#inspect-network-configuration) |
| `ip route` | the routing table and the default gateway | [04](04-networking-ssh.md#inspect-network-configuration) |
| `nmcli device status` | which interfaces NetworkManager manages | [04](04-networking-ssh.md#inspect-network-configuration) |
| `sudoedit /etc/hosts` | adds the two hostnames to name resolution | [04](04-networking-ssh.md#inspect-network-configuration) |
| `getent hosts linux-server01` | resolves a name the way the system does, not the way `ping` does | [04](04-networking-ssh.md#inspect-network-configuration) |
| `ping -c 4 <peer-ip-address>` | four packets, enough to prove the path | [04](04-networking-ssh.md#inspect-network-configuration) |
| `sudo systemctl enable --now sshd` | starts the SSH daemon and enables it at boot | [04](04-networking-ssh.md#configure-ssh-server) |
| `ssh ahmedlab@linux-server01` | the login test that matters | [04](04-networking-ssh.md#configure-ssh-server) |
| `ssh-keygen -t ed25519` | creates a key pair | [04](04-networking-ssh.md#ssh-key-authentication-optional) |
| `ssh-copy-id ahmedlab@linux-server01` | installs the public key on the server | [04](04-networking-ssh.md#ssh-key-authentication-optional) |
| `sudo ss -tulpn \| grep ':22'` | which process is listening on port 22 | [04](04-networking-ssh.md#troubleshooting) |
| `sudo journalctl -u sshd --since "15 minutes ago"` | what sshd said when the login failed | [04](04-networking-ssh.md#troubleshooting) |

## systemd, firewalld and SELinux

| Command | What it does | Guide |
| --- | --- | --- |
| `systemctl status sshd` | state, recent log lines and the unit file path | [05](05-services-security.md#systemd-service-practice) |
| `systemctl is-enabled sshd`, `systemctl is-active sshd` | the two questions separately, which is what a script needs | [05](05-services-security.md#systemd-service-practice) |
| `sudo journalctl -u sshd --since "30 minutes ago"` | the unit's journal | [05](05-services-security.md#systemd-service-practice) |
| `sudo systemctl enable --now firewalld` | starts the firewall and enables it at boot | [05](05-services-security.md#firewalld) |
| `sudo firewall-cmd --get-active-zones` | which zone each interface is in | [05](05-services-security.md#firewalld) |
| `sudo firewall-cmd --list-all` | services, ports and sources for the default zone | [05](05-services-security.md#firewalld) |
| `sudo firewall-cmd --add-service=ssh --permanent` | allows SSH, persistently | [05](05-services-security.md#firewalld) |
| `sudo firewall-cmd --reload` | applies the permanent rules without dropping the session | [05](05-services-security.md#firewalld) |
| `getenforce`, `sestatus` | whether SELinux is enforcing, and its mode and policy | [05](05-services-security.md#selinux) |
| `ls -Zd /srv /data` | the SELinux context of a path | [05](05-services-security.md#selinux) |
| `sudo restorecon -Rv /srv` | puts the default context back on a tree | [05](05-services-security.md#selinux) |
| `sudo ausearch -m AVC -ts recent` | the denials SELinux recorded | [05](05-services-security.md#selinux) |

## NFS and AutoFS

| Command | What it does | Guide |
| --- | --- | --- |
| `sudo dnf install -y nfs-utils` | the client and server tools | [06](06-nfs-autofs.md#server-configuration) |
| `sudoedit /etc/exports` | where the export is declared | [06](06-nfs-autofs.md#server-configuration) |
| `sudo exportfs -rav` | re-reads the exports and re-exports them | [06](06-nfs-autofs.md#server-configuration) |
| `sudo exportfs -v` | what is exported, to whom, with which options | [06](06-nfs-autofs.md#verification) |
| `sudo systemctl enable --now nfs-server` | starts the NFS server | [06](06-nfs-autofs.md#server-configuration) |
| `sudo firewall-cmd --add-service=nfs --permanent` (also `mountd`, `rpc-bind`) | the three services NFSv3 needs | [06](06-nfs-autofs.md#server-configuration) |
| `showmount -e linux-server01` | the client asking the server what it exports | [06](06-nfs-autofs.md#client-test-a-temporary-mount-first) |
| `sudo mount -t nfs linux-server01:/srv/nfs/shared /mnt/nfs-test` | a temporary mount, before making it automatic | [06](06-nfs-autofs.md#client-test-a-temporary-mount-first) |
| `sudo umount /mnt/nfs-test` | removes the temporary mount | [06](06-nfs-autofs.md#client-test-a-temporary-mount-first) |
| `sudo systemctl enable --now autofs` | starts the automounter | [06](06-nfs-autofs.md#configure-autofs-on-the-client) |
| `ls -la /mnt/nfs/shared` | the access that triggers the mount | [06](06-nfs-autofs.md#configure-autofs-on-the-client) |
| `findmnt /mnt/nfs/shared` | proves AutoFS mounted it | [06](06-nfs-autofs.md#verification) |

## Scripts and cron

| Command | What it does | Guide |
| --- | --- | --- |
| `chmod +x scripts/system_report.sh` | makes the script executable | [07](07-bash-automation.md#1-system-report) |
| `./scripts/system_report.sh` | host, disks, failed units, SELinux and firewall state | [07](07-bash-automation.md#1-system-report) |
| `sudo ./scripts/create_users.sh sample-data/users-to-create.txt` | creates the users listed in the file | [07](07-bash-automation.md#2-create-test-users-from-a-file) |
| `sudo userdel -r labuser1` | removes a test user and its home directory | [07](07-bash-automation.md#2-create-test-users-from-a-file) |
| `sudo ./scripts/backup_directory.sh <source> <backup-dir>` | writes a timestamped `tar.gz` | [07](07-bash-automation.md#3-back-up-a-test-directory) |
| `tar -tzf <archive>` | lists an archive without extracting it | [07](07-bash-automation.md#3-back-up-a-test-directory) |
| `tar -xzf <archive> -C <dir>` | extracts it, which is the restore test | [07](07-bash-automation.md#3-back-up-a-test-directory) |
| `crontab -e` | schedules the report script | [07](07-bash-automation.md#4-schedule-a-task-with-cron-optional) |

## When something is broken

| Symptom | Start with | Guide |
| --- | --- | --- |
| a service will not start | `systemctl status <service>`, `journalctl -u <service> -b` | [08](08-troubleshooting.md#service-does-not-start) |
| a mount is missing after a reboot | `findmnt`, `sudo mount -av`, `journalctl -b \| grep -i mount` | [08](08-troubleshooting.md#disk-or-mount-problem) |
| a host cannot be reached | `ip -br address`, `ip route`, `getent hosts`, `ping` | [08](08-troubleshooting.md#network-problem) |
| a port is open but nothing arrives | `firewall-cmd --list-all`, `ss -tulpn` | [08](08-troubleshooting.md#firewall-problem) |
| a service works but is denied | `ausearch -m AVC -ts recent`, `ls -Z` | [08](08-troubleshooting.md#selinux-denial) |

## The final checks

`docs/09-validation.md` is the checklist: host and OS, users, storage, network and
SSH, security, NFS and AutoFS, then a reboot test. Run it after the lab, not
during it, and save the output under `evidence/`.
