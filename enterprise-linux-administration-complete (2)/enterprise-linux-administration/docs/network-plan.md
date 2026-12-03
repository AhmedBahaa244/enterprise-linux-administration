# Network plan

The lab uses a private virtual network shared by both virtual machines.

| Host | Example address | Purpose |
|---|---|---|
| linux-server01 | 192.168.56.10/24 | NFS server and administration |
| linux-client01 | 192.168.56.20/24 | SSH and NFS client |

These are example addresses. Use the addresses assigned by your own VMware or VirtualBox network.

Check configuration:

```bash
ip -br address
ip route
nmcli device status
```

Connectivity tests:

```bash
ping -c 4 <other-vm-ip>
getent hosts linux-server01
getent hosts linux-client01
```
