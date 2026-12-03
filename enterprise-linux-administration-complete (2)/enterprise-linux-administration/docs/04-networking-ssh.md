# 04 - Networking and SSH

## Objective

Verify connectivity and administer the server remotely from the client.

## Inspect network configuration

On both machines:

```bash
ip -br link
ip -br address
ip route
nmcli device status
nmcli connection show
```

Check reachability using the other VM's actual IP:

```bash
ping -c 4 <peer-ip-address>
```

Check name resolution. For a small isolated lab, `/etc/hosts` can be used:

```bash
sudoedit /etc/hosts
```

Example entries (replace with your actual addresses):

```text
192.168.56.10 linux-server01
192.168.56.20 linux-client01
```

Test:

```bash
getent hosts linux-server01
getent hosts linux-client01
```

## Configure SSH server

On the server:

```bash
sudo dnf install -y openssh-server
sudo systemctl enable --now sshd
sudo systemctl status sshd
```

If firewalld is active, allow the SSH service:

```bash
sudo firewall-cmd --get-active-zones
sudo firewall-cmd --add-service=ssh --permanent
sudo firewall-cmd --reload
sudo firewall-cmd --list-services
```

From the client:

```bash
ssh ahmedlab@linux-server01
```

Use the username and hostname configured in your own lab.

## SSH key authentication (optional)

On the client, as the account that will connect:

```bash
ssh-keygen -t ed25519
ssh-copy-id ahmedlab@linux-server01
ssh ahmedlab@linux-server01
```

Do not upload private keys to GitHub. Keep private key files on your own machine.

## Troubleshooting

```bash
systemctl status sshd
sudo journalctl -u sshd --since "15 minutes ago"
sudo ss -tulpn | grep ':22'
sudo firewall-cmd --list-all
```

Check the IP, route, DNS/hosts entry, service state, and firewall rule before editing SSH configuration.
