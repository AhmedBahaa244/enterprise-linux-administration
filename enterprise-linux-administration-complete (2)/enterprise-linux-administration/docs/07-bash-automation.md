# 07 - Bash automation

## Objective

Use small scripts to make repeated administration tasks more consistent.

All scripts in `scripts/` are intentionally simple and should be reviewed before use.

## 1. System report

Run:

```bash
chmod +x scripts/system_report.sh
./scripts/system_report.sh
```

The report displays hostname, OS release, uptime, IP addresses, disks, filesystems, failed systemd units, SELinux mode, and firewalld state.

## 2. Create test users from a file

Review `sample-data/users-to-create.txt` first. It contains disposable sample account names.

Run:

```bash
sudo ./scripts/create_users.sh sample-data/users-to-create.txt
```

Verify:

```bash
id labuser1
id labuser2
```

The script does not set passwords. Set them interactively only if you need to log in as those test users:

```bash
sudo passwd labuser1
```

Remove test accounts after the lab if they are no longer needed:

```bash
sudo userdel -r labuser1
sudo userdel -r labuser2
```

## 3. Back up a test directory

Create sample data:

```bash
mkdir -p ~/backup-demo/source ~/backup-demo/archives
echo "First backup test" > ~/backup-demo/source/readme.txt
```

Run:

```bash
sudo ./scripts/backup_directory.sh "$HOME/backup-demo/source" "$HOME/backup-demo/archives"
```

List the archive:

```bash
ls -lh ~/backup-demo/archives
tar -tzf ~/backup-demo/archives/source-*.tar.gz
```

For a restore test, extract the archive into a separate temporary directory:

```bash
mkdir -p ~/backup-demo/restore-test
tar -xzf ~/backup-demo/archives/source-*.tar.gz -C ~/backup-demo/restore-test
find ~/backup-demo/restore-test -type f -ls
```

Do not test backup scripts against important production data.

## 4. Schedule a task with cron (optional)

Edit the current user's crontab:

```bash
crontab -e
```

Example: run a report every day at 08:00 and append output to a log:

```text
0 8 * * * /absolute/path/to/scripts/system_report.sh >> /absolute/path/to/system-report.log 2>&1
```

Use absolute paths. Verify the cron service and the user's crontab. Remove the test entry after validation if it is no longer needed.
