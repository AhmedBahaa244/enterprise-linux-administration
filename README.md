# Enterprise Linux Administration Lab

A hands-on Rocky Linux 9 lab, written as a set of guides plus small Bash scripts: two virtual
machines on a private network, and the administration work a junior Linux or DevOps role actually
involves. Users, groups and permissions; LVM and XFS storage with persistent mounts; networking and
SSH; systemd, firewalld and SELinux; an NFS export mounted by AutoFS on the client; and a few
scripts that make repeated tasks consistent.

**Status: guides and scripts, no recorded run.** This repository is the lab manual and the
automation, not a log of a finished lab. There are no screenshots, no saved command output, and
every row in `docs/completion-checklist.md` still reads `Not started`. Nothing here shows that the
tasks were executed on a machine, and the README does not claim they were.

That is on purpose. The checklist, the validation guide and the troubleshooting log are the places
to record what happens on real machines, and they are empty until someone runs the lab and fills
them in.

## Start here

The guides are meant to be done in order, on two machines. If you only have one,
do everything on the server and skip the steps that need a second host; each
guide says which ones those are.

| Step | Guide | What you should have at the end |
| --- | --- | --- |
| 1 | [Lab setup](docs/01-lab-setup.md) | two Rocky Linux 9 VMs, hostnames set, packages updated, time synced, the machines able to reach each other |
| 2 | [Users and permissions](docs/02-users-permissions.md) | a `linuxadmins` group, two users, a sudoers rule that passes `visudo -c`, and a shared directory with the setgid bit |
| 3 | [Storage](docs/03-storage-lvm.md) | an LVM logical volume with XFS on it, mounted at `/data`, and still mounted after a reboot |
| 4 | [Networking and SSH](docs/04-networking-ssh.md) | `/etc/hosts` entries that resolve both machines, sshd hardened, the firewall allowing SSH |
| 5 | [Services and security](docs/05-services-security.md) | a service you can start, stop and read the journal for; firewalld with named services; SELinux left enforcing, with its denials read rather than disabled |
| 6 | [NFS and AutoFS](docs/06-nfs-autofs.md) | an export on the server, a working temporary mount, then an AutoFS mount that appears on access |
| 7 | [Bash automation](docs/07-bash-automation.md) | the four scripts run and produce what they claim |
| 8 | [Troubleshooting](docs/08-troubleshooting.md) | a method to follow, and the incident log template you fill in when something breaks |
| 9 | [Validation](docs/09-validation.md) | every check green, `docs/completion-checklist.md` filled in, output saved under `evidence/` |

[docs/commands-reference.md](docs/commands-reference.md) is the same commands as
one page, grouped by area, if you want to look one up instead of reading a guide.

## What is in this repository today

| Area | What actually exists | Files |
|---|---|---|
| Lab design and setup | Two Rocky Linux 9 VMs, suggested resources, hostnames, package baseline, network plan with example addresses | `docs/01-lab-setup.md`, `docs/network-plan.md` |
| Users and permissions | Group, users, sudoers rule, shared directory, ACL practice, verification steps | `docs/02-users-permissions.md` |
| Storage | Identifying the extra disk, PV/VG/LV, XFS, `/etc/fstab` entry, online extension | `docs/03-storage-lvm.md` |
| Networking and SSH | Interface inspection, sshd hardening, optional key authentication, troubleshooting | `docs/04-networking-ssh.md` |
| Services and security | systemd unit practice, firewalld zones and rules, SELinux modes and contexts | `docs/05-services-security.md` |
| File sharing | NFS export on the server, temporary client mount, then AutoFS with a persistent automount | `docs/06-nfs-autofs.md` |
| Automation | Four Bash scripts, documented with run and verification commands | `docs/07-bash-automation.md`, `scripts/` |
| Troubleshooting | A general method, command cheat sheet, and an empty incident log template | `docs/08-troubleshooting.md`, `docs/troubleshooting-log.md` |
| Validation | Final checks per area, a reboot test, and a completion rule | `docs/09-validation.md`, `docs/completion-checklist.md` |
| Diagram | One Mermaid source file for the lab topology | `diagrams/architecture.mmd` |
| Config examples | Commented example entries for the NFS export and both AutoFS files | `config-examples/` |
| Sample input | Two disposable usernames for the user-creation script | `sample-data/users-to-create.txt` |

## The topology the guides build

This is what the nine guides walk you through, and it is the diagram in
`diagrams/architecture.mmd`. No machine in it exists in this repository: you build both VMs
yourself, and nothing here provisions them.

```mermaid
flowchart TB
    Admin["Administrator workstation"]
    Client["linux-client01<br/>Rocky Linux 9"]
    Server["linux-server01<br/>Rocky Linux 9"]
    Storage[("LVM logical volume<br/>XFS mounted at /data")]
    Export["NFS export<br/>/srv/nfs/shared"]
    AutoFS["AutoFS mount<br/>/mnt/nfs/shared"]
    Security["firewalld + SELinux"]

    Admin -->|SSH| Server
    Client -->|SSH and network tests| Server
    Server --> Storage
    Server --> Export
    Client -->|NFS request| Export
    Export --> AutoFS
    Security -.->|protects| Server
```

Both VMs sit on one private virtual network. The addresses in `docs/network-plan.md`
(`192.168.56.10` and `192.168.56.20`) are examples from a host-only VMware or VirtualBox network,
not values to copy blindly.

## Repository structure

```text
enterprise-linux-administration/
├── README.md
├── LICENSE
├── config-examples/
│   ├── auto.master.example
│   ├── exports.example
│   └── shared.autofs.example
├── diagrams/
│   └── architecture.mmd
├── docs/
│   ├── 01-lab-setup.md
│   ├── 02-users-permissions.md
│   ├── 03-storage-lvm.md
│   ├── 04-networking-ssh.md
│   ├── 05-services-security.md
│   ├── 06-nfs-autofs.md
│   ├── 07-bash-automation.md
│   ├── 08-troubleshooting.md
│   ├── 09-validation.md
│   ├── commands-reference.md
│   ├── completion-checklist.md
│   ├── network-plan.md
│   └── troubleshooting-log.md
├── sample-data/
│   └── users-to-create.txt
└── scripts/
    ├── backup_directory.sh
    ├── check_lab.sh
    ├── create_users.sh
    └── system_report.sh
```

There is no `evidence/` directory yet. `docs/09-validation.md` refers to one as the place to save
your own command output, and it is not created until you have output to put in it. There is also no
`.gitignore` and no CI workflow in this repository.

## The scripts

Each script is deliberately small and self-contained: no shared library, no configuration file, no
dependencies beyond coreutils and the system tools already on Rocky Linux 9. They are written for a
disposable lab machine, and none of them has an automated test in this repository.

| Script | What it does | Arguments | Notes |
|---|---|---|---|
| `scripts/system_report.sh` | Prints hostname, OS release, uptime, IP addresses, disks and filesystems, failed systemd units, SELinux mode and firewalld state | none | Read-only. Calls `sudo firewall-cmd --state`, so it may prompt for a password |
| `scripts/check_lab.sh` | Checks that the tools and services the lab needs are present, printing `OK` or `Check needed` per item | none | Read-only. A `Check needed` line means a tool is missing or a service is stopped, not that the check failed |
| `scripts/create_users.sh` | Creates each username listed in a text file, one per line | `USER_LIST_FILE` | Must run as root. Skips blank lines, `#` comments and names that do not match `^[a-z_][a-z0-9_-]*[$]?$`, and skips users that already exist. Does not set passwords |
| `scripts/backup_directory.sh` | Writes a timestamped `tar.gz` of a directory into a backup directory | `SOURCE_DIR BACKUP_DIR` | Refuses to run if the backup directory is inside the source directory. Prints the archive path and its size |

## How to run the lab

### 1. Build the two virtual machines

Follow `docs/01-lab-setup.md`: two Rocky Linux 9 VMs, the server with a second 10 GB virtual disk
that is only used for the LVM exercise, both on the same private network, hostnames set, packages
updated. Before you go on, check the two machines can see each other:

```bash
hostnamectl
ip -br address
ping -c 4 192.168.56.20     # the client, from the server
```

### 2. Work through the guides in order

`02` users and permissions, `03` storage, `04` networking and SSH, `05` services and security,
`06` NFS and AutoFS. Each guide ends with its own verification commands; run them before moving on.
If you want the short version of each, these are the commands that prove the step worked:

```bash
# after 02 - users, sudo and the shared directory
id ahmedlab; getent group linuxadmins; sudo visudo -c; ls -ld /srv/team

# after 03 - storage
sudo pvs; sudo vgs; sudo lvs; findmnt /data; df -hT /data

# after 04 - network and SSH, from the client
getent hosts linux-server01; ssh ahmedlab@linux-server01

# after 05 - firewall and SELinux
getenforce; sudo firewall-cmd --state; sudo firewall-cmd --list-all

# after 06 - NFS and AutoFS, on the server then the client
sudo exportfs -v
findmnt /mnt/nfs/shared
```

Anything that fails there is what `docs/08-troubleshooting.md` is for, and
`docs/commands-reference.md` has the full list of commands with a link to the
section that explains each one.

### 3. Run the scripts

Read a script before running it with `sudo`.

```bash
chmod +x scripts/*.sh

# Read-only checks, safe anywhere
./scripts/check_lab.sh
./scripts/system_report.sh

# Creates local users from the sample list (root)
sudo ./scripts/create_users.sh sample-data/users-to-create.txt

# Backup a test directory into a separate backup directory
mkdir -p ~/lab-test/source ~/lab-test/backups
echo "Linux administration lab" > ~/lab-test/source/notes.txt
sudo ./scripts/backup_directory.sh ~/lab-test/source ~/lab-test/backups
```

### 4. Validate and record

Work through `docs/09-validation.md`, including the reboot test, then set each row of
`docs/completion-checklist.md` to `In progress` or `Completed` as it passes. Save the output you
relied on under `evidence/`, with anything sensitive trimmed out.

## The names and paths this lab uses

Every guide uses the same names, so they are worth having in one place. If your
own lab uses different ones, change them in the guide you are working from and
keep them consistent after that.

| What | Value | Where it comes from |
| --- | --- | --- |
| Server hostname | `linux-server01`, `192.168.56.10` | [network plan](docs/network-plan.md) |
| Client hostname | `linux-client01`, `192.168.56.20` | [network plan](docs/network-plan.md) |
| Admin group | `linuxadmins` | [02](docs/02-users-permissions.md) |
| Users | `ahmedlab`, `testuser` (the scripts also create `labuser1` and `labuser2`) | [02](docs/02-users-permissions.md), `sample-data/users-to-create.txt` |
| Shared directory | `/srv/team`, mode `2770`, owner `root:linuxadmins` | [02](docs/02-users-permissions.md) |
| Extra disk on the server | `/dev/sdb`, 10 GB, unused | [01](docs/01-lab-setup.md) |
| Volume group and logical volume | `vg_data` / `lv_shared`, 6 GB | [03](docs/03-storage-lvm.md) |
| Filesystem and mountpoint | XFS on `/data` | [03](docs/03-storage-lvm.md) |
| NFS export | `/srv/nfs/shared` to `192.168.56.0/24`, `rw,sync,root_squash` | [06](docs/06-nfs-autofs.md) |
| NFS group | `nfsusers` | [06](docs/06-nfs-autofs.md) |
| AutoFS map | `/etc/auto.nfs`, mounted at `/mnt/nfs/shared`, timeout 60 | [06](docs/06-nfs-autofs.md) |
| Ports | 22 for SSH, 2049 and the rpcbind and mountd services for NFS | [04](docs/04-networking-ssh.md), [06](docs/06-nfs-autofs.md) |

## In progress

- **Evidence.** No screenshots and no command output are committed. `docs/completion-checklist.md`
  lists all nineteen tasks as `Not started`, and `docs/troubleshooting-log.md` contains the entry
  template with no entries under it.
- **Script tests.** The four scripts have no automated tests, no `shellcheck` run and no CI
  workflow. They have been written to fail loudly (strict mode where it matters, explicit argument
  checks) but that is not the same as being tested.
- **Restore test.** `docs/07-bash-automation.md` documents extracting an archive into a temporary
  directory, but no restore has been recorded.
- **Repeatability.** Every step is typed by hand. Nothing turns the guides into an idempotent
  configuration.

## What I'd do next

Run the lab end to end on two VMs and record the evidence first, because everything below is worth
less without it.

After that, in order:

1. Fill `docs/completion-checklist.md` from the actual run and add sanitized output and screenshots
   under `evidence/`, with the real incidents written into `docs/troubleshooting-log.md`.
2. Add `shellcheck` and a small GitHub Actions workflow that runs it on every push, so the scripts
   are checked rather than trusted.
3. Convert the repeated parts (users, group, sudoers rule, LVM, export, firewalld rules) into an
   Ansible playbook, and keep the guides as the explanation of what the playbook does.
4. Add a restore test to the backup script's documented flow, so a backup is only called done once
   a restore from it has succeeded.
5. Add the `.gitignore` this repository does not have yet, covering editor files and any local
   output.

## Notes and limitations

- The IP addresses, disk sizes and VM resources in the guides are examples. Use what your own
  hypervisor assigns.
- The scripts create real local users and real archives. Run them on a disposable VM, not on a
  machine you care about.
- `docs/05-services-security.md` and the troubleshooting guide tell you to read SELinux denials
  instead of disabling SELinux. Keep it that way.
- Restrict NFS exports to the lab subnet, as `config-examples/exports.example` shows.
- No credentials, keys or private machine details are committed.

## License

MIT, see [LICENSE](LICENSE).
