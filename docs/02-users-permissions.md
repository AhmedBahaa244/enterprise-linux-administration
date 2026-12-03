# 02 - Users, groups, sudo, and permissions

## Objective

Create a small team structure and a shared directory with controlled access.

## Create a group and users

On `linux-server01`:

```bash
sudo groupadd linuxadmins
sudo useradd -m -s /bin/bash ahmedlab
sudo useradd -m -s /bin/bash testuser
sudo usermod -aG linuxadmins ahmedlab
```

Set passwords interactively:

```bash
sudo passwd ahmedlab
sudo passwd testuser
```

Check account information:

```bash
id ahmedlab
id testuser
getent group linuxadmins
```

## Configure sudo for the admin group

Use `visudo` so syntax is checked:

```bash
sudo visudo -f /etc/sudoers.d/linuxadmins
```

Add this line:

```text
%linuxadmins ALL=(ALL) ALL
```

Set the correct permissions:

```bash
sudo chmod 0440 /etc/sudoers.d/linuxadmins
sudo visudo -c
sudo -l -U ahmedlab
```

Only grant administrative access to accounts that need it.

## Create a shared directory

```bash
sudo mkdir -p /srv/team
sudo chown root:linuxadmins /srv/team
sudo chmod 2770 /srv/team
```

The `2` in `2770` sets the setgid bit. New files and directories inherit the directory's group.

Test as a member of `linuxadmins`:

```bash
sudo -u ahmedlab touch /srv/team/admin-note.txt
ls -ld /srv/team
ls -l /srv/team
```

## ACL practice

Install ACL tools if needed:

```bash
sudo dnf install -y acl
```

Give `testuser` read and execute access without changing the owning group:

```bash
sudo setfacl -m u:testuser:rx /srv/team
getfacl /srv/team
```

Remove that ACL entry after testing:

```bash
sudo setfacl -x u:testuser /srv/team
```

## Verification checklist

- `id` shows the expected supplementary group.
- `visudo -c` reports valid syntax.
- The admin user receives the expected sudo permissions.
- The shared directory has the expected owner, group, and mode.
- A user outside the group cannot write to the directory.
