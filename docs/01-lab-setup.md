# 01 - Lab setup

## Objective

Build two Rocky Linux 9 virtual machines that can communicate over a private virtual network.

## Virtual machines

### Server

- Name: `linux-server01`
- OS: Rocky Linux 9
- CPU: 2 vCPU
- RAM: 2–4 GB
- Disk 1: 30 GB (operating system)
- Disk 2: 10 GB (lab storage only)

### Client

- Name: `linux-client01`
- OS: Rocky Linux 9
- CPU: 2 vCPU
- RAM: 2 GB
- Disk: 20 GB

Both VMs must be attached to the same private network. NAT can be added separately if internet access is required for package installation.

## Initial configuration

On each machine, check the OS and hostname:

```bash
cat /etc/os-release
hostnamectl
```

Set the hostnames:

```bash
sudo hostnamectl set-hostname linux-server01
# Run on the client instead:
sudo hostnamectl set-hostname linux-client01
```

Reopen the terminal or log out and back in to see the updated shell prompt.

Update packages:

```bash
sudo dnf update -y
```

Install useful administration tools:

```bash
sudo dnf install -y vim nano bash-completion lsof tree tar gzip \
  chrony bind-utils iproute net-tools policycoreutils-python-utils
```

Enable time synchronization:

```bash
sudo systemctl enable --now chronyd
timedatectl
chronyc tracking
```

## Network verification

Find the interface and assigned address:

```bash
ip -br address
ip route
```

Use the actual addresses from your environment. Example:

```bash
ping -c 4 192.168.56.20
```

Run the reverse test from the client to the server. If ping fails, inspect the VM network mode, IP address, subnet mask, and firewall before changing anything.

## Record the environment

Save the following output in your own lab notes:

```bash
hostnamectl
cat /etc/os-release
ip -br address
lsblk
free -h
```

Do not publish public IP addresses or sensitive machine information.
