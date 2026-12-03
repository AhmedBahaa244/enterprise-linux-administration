# Enterprise Linux Administration Lab

A practical Linux administration project built to practise the skills covered in Red Hat System Administration I (RH124) and Red Hat System Administration II (RH134).

This repository documents the design, configuration, testing, and troubleshooting of a small two-machine Linux environment using Rocky Linux 9.

## Project goals

- Administer local users, groups, sudo access, and file permissions.
- Configure disks, partitions, LVM, XFS, and persistent mounts.
- Manage networking, SSH, and systemd services.
- Apply basic host security with SELinux and firewalld.
- Share files from a server to a client using NFS and AutoFS.
- Write Bash scripts for repeatable administration tasks.
- Keep clear records of tests, issues, and fixes.

## Lab design

| Host | Hostname | Main role |
|---|---|---|
| Server | `linux-server01` | Storage, NFS export, administration |
| Client | `linux-client01` | Remote access and NFS client tests |

Example private addresses (replace with the addresses assigned in your VM network):

- Server: `192.168.56.10/24`
- Client: `192.168.56.20/24`

Suggested VM resources:

| Resource | Server | Client |
|---|---:|---:|
| vCPU | 2 | 2 |
| RAM | 2–4 GB | 2 GB |
| System disk | 30 GB | 20 GB |
| Extra disk | 10 GB | Not required |

Use a private network shared by both VMs. The IP addresses above are examples, not values to copy blindly.

## Repository contents

```text
enterprise-linux-administration/
├── README.md
├── .gitignore
├── LICENSE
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
│   ├── network-plan.md
│   ├── troubleshooting-log.md
│   └── completion-checklist.md
├── diagrams/
│   └── architecture.mmd
├── config-examples/
│   ├── exports.example
│   ├── auto.master.example
│   └── shared.autofs.example
├── scripts/
│   ├── system_report.sh
│   ├── backup_directory.sh
│   ├── create_users.sh
│   └── check_lab.sh
└── sample-data/
    └── users-to-create.txt
```

## Recommended execution order

1. Read `docs/01-lab-setup.md` and prepare both VMs.
2. Complete the user and permission tasks.
3. Add and configure the server's extra virtual disk for LVM.
4. Configure network access and SSH.
5. Configure and test services, firewalld, and SELinux.
6. Configure NFS on the server and AutoFS on the client.
7. Run and test the Bash scripts.
8. Complete the validation checklist and add your own evidence.

## Run the scripts

Read each script before running it. The scripts are intended for a disposable learning environment.

```bash
chmod +x scripts/*.sh
./scripts/system_report.sh
```

Create the sample users (review the input file first):

```bash
sudo ./scripts/create_users.sh sample-data/users-to-create.txt
```

Create a backup of a test directory:

```bash
mkdir -p ~/project-test/source ~/project-test/backups
echo "Linux administration lab" > ~/project-test/source/notes.txt
sudo ./scripts/backup_directory.sh ~/project-test/source ~/project-test/backups
```

Run basic read-only checks:

```bash
./scripts/check_lab.sh
```

## Evidence and project honesty

This repository contains instructions, examples, and scripts. It does not claim that the lab has already been executed.

After completing a task, add your own sanitized screenshots or output under an `evidence/` directory. Update `docs/completion-checklist.md` only after you have tested the task. Never commit passwords, private keys, tokens, or sensitive machine details.

## Safety notes

- Do not run disk-formatting commands until you have positively identified the extra virtual disk.
- Do not experiment on your host computer's real disks.
- Do not disable SELinux as a shortcut; investigate denials and correct the policy or file context.
- Restrict NFS exports to the lab subnet.
- Use disposable test accounts and test data.
- Review scripts before running them with `sudo`.

## Learning references

- Rocky Linux documentation: https://docs.rockylinux.org/
- Red Hat Enterprise Linux documentation: https://docs.redhat.com/
- GNU Bash manual: https://www.gnu.org/software/bash/manual/
