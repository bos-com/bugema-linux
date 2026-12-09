# Bugema Linux Base Workstation: Ubuntu 26.04 LTS Installation Guide (Hyper-V)

**Project:** Bugema Linux — Bugema Open Source Community (BOSC)  
**Target Base:** Ubuntu 26.04 LTS (`amd64` / `x86_64`) — see [ADR-001](../architecture/adr/ADR-001-ubuntu-2604-lts.md)  
**Hypervisor:** Microsoft Hyper-V (Generation 2 / UEFI)

---

## 1. Purpose

This guide documents how to provision a clean, reproducible **Ubuntu 26.04 LTS** virtual machine in **Microsoft Hyper-V** to serve as the base workstation environment for Bugema Linux development, testing, and system administration.

## 2. Prerequisites

### Host Requirements (Windows 10/11 Pro, Enterprise, or Education)

- 64-bit CPU with hardware virtualization (Intel VT-x or AMD-V) and SLAT enabled in BIOS/UEFI.
- Minimum 8 GB host RAM (4 GB allocated to the VM).
- At least 45 GB of free disk space for the ISO and dynamic VHDX image.
- Microsoft **Hyper-V** feature enabled (`Hyper-V Management Tools` and `Hyper-V Platform`).
- Official **Ubuntu 26.04 LTS (`amd64`)** ISO image downloaded and checksum-verified (`SHA256SUMS`).

### Enabling Hyper-V (if not already enabled)

Run in an elevated (Administrator) PowerShell session and reboot if prompted:

```powershell
Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V -All
```

---

## 3. Activity 1 — Creating the Virtual Machine in Hyper-V

### Option A: Automated Provisioning Script (Recommended)

Use [create-bugema-vm.ps1](../../scripts/hyperv/create-bugema-vm.ps1) from an elevated PowerShell window:

```powershell
.\scripts\hyperv\create-bugema-vm.ps1 `
    -VMName "bugema-linux-base" `
    -IsoPath "C:\ISOs\ubuntu-26.04-desktop-amd64.iso" `
    -MemoryStartupGB 4 `
    -DiskSizeGB 40 `
    -ProcessorCount 2
```

### Option B: Manual Creation via Hyper-V Manager

1. Open **Hyper-V Manager** -> **Action** -> **New** -> **Virtual Machine...**.
2. **Name and Location:** Set name to `bugema-linux-base`.
3. **Specify Generation:** Select **Generation 2** (UEFI firmware, aligned with [ADR-005](../architecture/adr/ADR-005-security-architecture.md)).
4. **Assign Memory:** Set startup memory to **4096 MB** (Dynamic Memory optional: 2048 MB min / 4096 MB max).
5. **Configure Networking:** Connect to **Default Switch** (provides NAT internet access from host).
6. **Connect Virtual Hard Disk:** Create a new virtual hard disk (`bugema-linux-base.vhdx`), **40 GB**.
7. **Installation Options:** Choose **Install an operating system from a bootable image file** and browse to the Ubuntu 26.04 LTS ISO.
8. **Post-Creation Security & CPU Settings:**
   - Open **Settings** for `bugema-linux-base`:
   - **Security:** Enable **Secure Boot** and set Template to **Microsoft UEFI Certificate Authority** (required for Ubuntu's signed shim bootloader; Windows-only template will block boot).
   - **Processor:** Set Virtual Processors to **2**.
   - **Firmware:** Ensure DVD Drive is above Hard Drive in the boot order for initial installation.

---

## 4. Activity 2 — Installing Ubuntu 26.04 LTS

1. In Hyper-V Manager, right-click `bugema-linux-base` -> **Connect...** -> **Start**.
2. At the GRUB menu, select **Try or Install Ubuntu**.
3. Follow the Ubuntu installer wizard:
   - **Language & Keyboard:** English (US).
   - **Accessibility & Network:** Verify wired Ethernet (`eth0` / `enp*`) obtains a DHCP lease via Hyper-V Default Switch.
   - **Installation Type:** Select **Interactive installation** and **Default selection** (or minimal utilities for a leaner base).
   - **Disk Partitioning:** Select **Erase disk and install Ubuntu** (uses GPT/EFI system partition on the 40 GB VHDX).
   - **Account Setup (Activity 3 foundation):**
     - Your name: `Bugema Admin` (or student name)
     - Computer's name (hostname): `bugema-workstation`
     - Username: standard non-root user (e.g., `bugema` or student username)
     - Strong password; keep **Require my password to log in** enabled.
   - **Timezone:** `Africa/Kampala` (EAT, UTC+3).
4. Complete the installation and click **Restart Now**.
5. When prompted to remove the installation medium, press **Enter** (and verify in Hyper-V Settings that the DVD drive is ejected or ordered after the Hard Drive).
6. Log in as your standard user account and verify the desktop/shell loads cleanly.

---

## 5. Required Installation Screenshots Checklist

Store captured PNG screenshots in `docs/installation/screenshots/` using consistent names:

| Step | Expected Screenshot File | What to Capture |
| :--- | :--- | :--- |
| 1a | [01-hyperv-vm-wizard.jpg](screenshots/01-hyperv-vm-wizard.jpg) | Hyper-V New Virtual Machine Wizard (`Ubuntu26.04`, Gen 2) |
| 1b | [02-hyperv-vm-running.jpg](screenshots/02-hyperv-vm-running.jpg) | Hyper-V Manager showing `Ubuntu26.04` Running (Gen 2, 2048 MB, Checkpoint) |
| 2 | `02-ubuntu-grub-boot.png` | Ubuntu 26.04 LTS GRUB boot screen inside Hyper-V VMConnect |
| 3 | `03-ubuntu-installer-disk.png` | Ubuntu installer disk partitioning / summary screen |
| 4 | `04-ubuntu-user-setup.png` | Standard user and hostname configuration step |
| 5 | [05-ubuntu-install-complete.jpg](screenshots/05-ubuntu-install-complete.jpg) | Installation complete / first login desktop screen |
| 6 | `06-post-install-terminal.png` | Terminal showing `cat /etc/os-release` and `hostnamectl` |

---

## 6. Troubleshooting Common Hyper-V + Ubuntu Issues

- **VM fails to boot ISO with Security Violation:** Open VM **Settings** -> **Security** and change Secure Boot template from *Microsoft Windows* to **Microsoft UEFI Certificate Authority**.
- **No network inside VM:** Verify the virtual NIC is attached to **Default Switch** and run `ip a` + `sudo dhclient` or `nmcli device status` inside Ubuntu.
- **Low screen resolution in VMConnect:** Install `linux-cloud-tools-virtual` or configure GRUB (`video=hyperv_fb:1920x1080`) if Enhanced Session is not active.
