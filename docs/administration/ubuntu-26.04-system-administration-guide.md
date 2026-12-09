# Bugema Linux Base Workstation: Ubuntu 26.04 LTS System Administration Guide

**Project:** Bugema Linux — Bugema Open Source Community (BOSC)  
**Target OS:** Ubuntu 26.04 LTS (`amd64`)  
**Automation Script:** [bugema-workstation-setup.sh](../../scripts/admin/bugema-workstation-setup.sh)

---

## 1. Overview

This guide documents the post-installation Linux administration tasks required to configure, harden, and validate an Ubuntu 26.04 LTS virtual machine as the foundation for a Bugema Linux workstation (Activities 3–8).

All administrative commands follow the principle of least privilege ([ADR-005](../architecture/adr/ADR-005-security-architecture.md)): daily work runs under a standard user account, with `sudo` elevation used only for system-level changes.

---

## 2. Activity 3 — Standard User Account and Administrative Privileges

Ubuntu disables direct root password login by default and grants administrative privileges through membership in the `sudo` group.

```bash
# Verify current non-root user and groups
whoami
id

# Create an additional standard user and grant sudo privileges
sudo adduser bugema-admin
sudo usermod -aG sudo bugema-admin

# Verify sudo group membership and privilege test
getent group sudo
sudo -l
sudo whoami
```

**Expected outcome:** `whoami` returns the standard username, `sudo whoami` returns `root`, and `getent group sudo` lists the administrative user.

**Captured Evidence:**
- [01-user-account-creation.jpg](evidence/01-user-account-creation.jpg) (`sudo adduser john` on `medisoft@bugema`)
- [02-sudo-and-os-release.jpg](evidence/02-sudo-and-os-release.jpg) (`sudo usermod -aG sudo john`, `id john`, `getent group sudo`, `/etc/os-release`)

---

## 3. Activity 4 — Hostname, Networking, and System Updates

### Hostname Configuration

```bash
sudo hostnamectl set-hostname bugema-workstation
hostnamectl
```

Ensure `/etc/hosts` maps `127.0.1.1` to `bugema-workstation` if not updated automatically.

### Network Verification

```bash
ip -brief addr
ip route
resolvectl status
getent hosts archive.ubuntu.com
ping -c 4 8.8.8.8
```

### System Updates (APT)

Aligned with [ADR-003](../architecture/adr/ADR-003-apt-deb-package-management.md):

```bash
sudo apt-get update
sudo apt-get upgrade -y
```

**Captured Evidence:** [03-hostname-network-updates.jpg](evidence/03-hostname-network-updates.jpg) (`hostnamectl`, `ip -brief addr`, `ip route`, `apt update && apt upgrade`)

---

## 4. Activity 5 — Linux Directory and File Management

Demonstrates standard FHS-aligned directory creation, file copying, renaming/moving, symbolic linking, searching, and inspection:

```bash
sudo mkdir -p /srv/bugema-workstation-demo/{docs,scripts,logs,archive}
echo "Bugema Linux Foundation Workstation" | sudo tee /srv/bugema-workstation-demo/docs/overview.txt
sudo cp /srv/bugema-workstation-demo/docs/overview.txt /srv/bugema-workstation-demo/archive/overview.bak
printf '#!/usr/bin/env bash\necho "Bugema Linux Check OK"\n' | sudo tee /srv/bugema-workstation-demo/scripts/check.sh
sudo mv /srv/bugema-workstation-demo/scripts/check.sh /srv/bugema-workstation-demo/scripts/healthcheck.sh
sudo ln -sfn /srv/bugema-workstation-demo/docs/overview.txt /srv/bugema-workstation-demo/README-link.txt

ls -laR /srv/bugema-workstation-demo
find /srv/bugema-workstation-demo -maxdepth 3
cat /srv/bugema-workstation-demo/README-link.txt
```

---

## 5. Activity 6 — Users, Groups, Permissions, and Ownership

Creates a collaborative group (`bosc-lab`), a non-privileged account (`bosc-student`), and a setgid shared workspace:

```bash
sudo groupadd -f bosc-lab
sudo useradd -m -s /bin/bash -G bosc-lab bosc-student

sudo mkdir -p /srv/bugema-workstation-demo/shared
sudo chown root:bosc-lab /srv/bugema-workstation-demo/shared
sudo chmod 2770 /srv/bugema-workstation-demo/shared

sudo touch /srv/bugema-workstation-demo/shared/lab-notes.txt
sudo chown bosc-student:bosc-lab /srv/bugema-workstation-demo/shared/lab-notes.txt
sudo chmod 0640 /srv/bugema-workstation-demo/shared/lab-notes.txt

# Verify permissions and ownership
id bosc-student
getent group bosc-lab
ls -ld /srv/bugema-workstation-demo/shared
stat /srv/bugema-workstation-demo/shared/lab-notes.txt
```

**Permission breakdown:**

- `2770` (`drwxrws---`): owner (`root`) and group (`bosc-lab`) have full read/write/execute access; setgid (`2`) ensures new files inherit the `bosc-lab` group; others have no access.
- `0640` (`-rw-r-----`): `bosc-student` can read/write; `bosc-lab` members can read; others have no access.

**Captured Evidence:** [04-directories-groups-permissions.jpg](evidence/04-directories-groups-permissions.jpg) (`mkdir -p`, `groupadd -f bosc-lab`, `chown root:bosc-lab`, `chmod 2770`, `ls -ld`)

---

## 6. Activity 7 — Software Installation and Removal Using APT

Demonstrates installing packages, verifying installed binaries/metadata, removing an unneeded package, and cleaning orphaned dependencies:

```bash
# Install packages
sudo apt-get install -y tree htop

# Verify installation
dpkg -l tree htop
which tree
tree --version

# Remove one package and prune unused dependencies
sudo apt-get remove -y htop
sudo apt-get autoremove -y

# Verify removal state
dpkg -s htop || true
```

**Captured Evidence:** [05-apt-install-remove.jpg](evidence/05-apt-install-remove.jpg) (`apt install -y tree htop`, `dpkg -l`, `apt remove -y htop`, `dpkg -s htop`)

---

## 7. Activity 8 — SSH Configuration and Connectivity Testing

Install and enable OpenSSH Server while keeping the firewall active with an explicit `OpenSSH` rule:

```bash
sudo apt-get install -y openssh-server ufw
sudo systemctl enable --now ssh
sudo ufw allow OpenSSH
sudo ufw --force enable

# Verify daemon and listening socket on TCP/22
sudo systemctl status ssh --no-pager
sudo ss -tulpn | grep :22
sudo ufw status verbose
```

### Key-Based SSH Connectivity Tests

1. **Loopback test (inside VM):**

```bash
ssh-keygen -t ed25519 -N "" -f ~/.ssh/id_ed25519
cat ~/.ssh/id_ed25519.pub >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
ssh -o BatchMode=yes localhost "hostname && whoami && uptime"
```

2. **Host-to-VM test (from Windows PowerShell):**

Identify the VM IP address via `ip -brief addr` (e.g., `172.x.x.x` on Hyper-V Default Switch), then from Windows PowerShell run:

```powershell
ssh <username>@<VM-IP-ADDRESS> "hostname && uname -a"
```

**Captured Evidence:** [06-ssh-ufw-connectivity.jpg](evidence/06-ssh-ufw-connectivity.jpg) (`openssh-server`, `ufw allow OpenSSH`, `ufw --force enable`, `systemctl status ssh`, `ssh localhost`)

---

## 8. Capturing Verifiable Terminal Evidence

To run Activities 3–8 and automatically save verbatim terminal logs on the VM, copy [bugema-workstation-setup.sh](../../scripts/admin/bugema-workstation-setup.sh) into the VM and run:

```bash
chmod +x bugema-workstation-setup.sh
sudo ./bugema-workstation-setup.sh --hostname bugema-workstation --evidence-dir ~/bugema-evidence
```

Then copy the generated `~/bugema-evidence/*.txt` files into `docs/administration/evidence/` in your feature branch and review them to ensure no private keys, passwords, or secrets are included ([SECURITY.md](../../SECURITY.md)).
