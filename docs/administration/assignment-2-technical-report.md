# Technical Report: Assignment 2 — Linux Installation and System Administration

**Project:** Bugema Linux (`https://github.com/bos-com/bugema-linux`)  
**Course:** Open Source Systems Practical Examination  
**Assignment:** Assignment 2 — Linux Installation and System Administration (100 Marks)  
**Student Name:** `[INSERT FULL NAME]`  
**Registration Number:** `[INSERT REGISTRATION NUMBER]`  
**GitHub Username:** `Demagalawrence`  
**Related Issue:** `[INSERT GITHUB ISSUE LINK, e.g., #XX]`  
**Feature Branch:** `docs/ubuntu-2604-workstation-setup`  
**Pull Request:** `[INSERT PULL REQUEST LINK]`  
**Submission Date:** `[INSERT DATE]`

---

## 1. Problem Statement

Bugema Linux requires a reproducible, documented, and securely configured **Ubuntu 26.04 LTS (`amd64`)** base virtual machine ([ADR-001](../architecture/adr/ADR-001-ubuntu-2604-lts.md)) before educational software packaging, Xfce desktop branding, and ISO automation can be layered on top. Without standardized VM provisioning, user privilege separation, package management workflows, and remote SSH administration procedures, contributors risk inconsistent environments and insecure default configurations.

## 2. Objectives

1. Provision a Generation 2 (UEFI + Secure Boot) virtual machine in Microsoft Hyper-V for Ubuntu 26.04 LTS.
2. Install Ubuntu 26.04 LTS cleanly with appropriate disk layout, locale, and timezone (`Africa/Kampala`).
3. Configure a non-root standard user account with `sudo` administrative privileges.
4. Set the workstation hostname, verify virtual networking and DNS resolution, and apply APT system updates.
5. Demonstrate Linux filesystem hierarchy navigation, directory/file operations, symbolic links, and permission/ownership controls (`chmod`, `chown`, groups, setgid).
6. Demonstrate APT software installation, verification, removal, and dependency cleanup.
7. Configure OpenSSH server with UFW firewall rules and verify key-based SSH connectivity.
8. Produce reproducible scripts, terminal evidence, screenshots, and repository documentation via GitHub issue/branch/PR workflow.

## 3. Architecture Alignment

This implementation adheres to the Bugema Linux Architecture Decision Records:

- **[ADR-001](../architecture/adr/ADR-001-ubuntu-2604-lts.md):** Uses Ubuntu 26.04 LTS (`amd64`) as the upstream foundation.
- **[ADR-003](../architecture/adr/ADR-003-apt-deb-package-management.md):** Uses `apt-get` and `dpkg` for all software lifecycle operations.
- **[ADR-005](../architecture/adr/ADR-005-security-architecture.md):** Enforces UEFI Secure Boot (`MicrosoftUEFICertificateAuthority`), least-privilege `sudo` access, `ufw` host firewalling, and key-based SSH authentication.

## 4. Implementation Process

### 4.1 Hyper-V Provisioning and Ubuntu 26.04 LTS Installation (Activities 1–2)

- Automated VM creation script: [create-bugema-vm.ps1](../../scripts/hyperv/create-bugema-vm.ps1)
- Step-by-step installation guide: [ubuntu-26.04-hyperv-installation-guide.md](../installation/ubuntu-26.04-hyperv-installation-guide.md)
- Key VM settings: Generation 2 UEFI, Secure Boot enabled (`MicrosoftUEFICertificateAuthority`), 2 vCPUs, 4 GB RAM, 40 GB dynamic VHDX, Hyper-V `Default Switch`.

### 4.2 System Administration and Evidence Capture (Activities 3–8)

- Automated setup & evidence-capture script: [bugema-workstation-setup.sh](../../scripts/admin/bugema-workstation-setup.sh)
- Step-by-step administration guide: [ubuntu-26.04-system-administration-guide.md](ubuntu-26.04-system-administration-guide.md)
- Implemented and verified:
  - Standard user + `sudo` group membership (`id`, `getent group sudo`, `sudo whoami`).
  - Hostname (`bugema-workstation`) via `hostnamectl`, IP/DNS verification (`ip -brief addr`, `ip route`, `resolvectl status`), and `apt-get update && apt-get upgrade -y`.
  - Directory/file operations under `/srv/bugema-workstation-demo` (`mkdir -p`, `cp`, `mv`, `ln -sfn`, `find`, `ls -laR`).
  - Group/permission isolation (`bosc-lab` group, `bosc-student` user, `chmod 2770` setgid directory, `chmod 0640` file, `chown`).
  - APT install/verify/remove (`tree`, `htop`, `dpkg -l`, `apt-get remove -y htop`, `apt-get autoremove -y`).
  - OpenSSH (`openssh-server`, `ufw allow OpenSSH`, `ufw --force enable`, `systemctl status ssh`, `ss -tulpn`, Ed25519 key connectivity check).

## 5. Tools and Technologies Used

| Category | Tool / Technology | Purpose |
| :--- | :--- | :--- |
| Hypervisor | Microsoft Hyper-V (Gen 2) | Virtualization of Ubuntu 26.04 LTS workstation |
| Host Automation | Windows PowerShell (`Hyper-V` module) | Reproducible VM creation and Secure Boot setup |
| Guest OS | Ubuntu 26.04 LTS (`amd64`) | Base operating system per ADR-001 |
| Package Management | `apt-get`, `dpkg` | System updates and package installation/removal |
| Security & Firewall | `sudo`, `ufw`, `openssh-server`, `ssh-keygen` | Least privilege, firewalling, encrypted remote access |
| Version Control | Git & GitHub (`bos-com/bugema-linux`) | Issue tracking, feature branching, Pull Request review |

## 6. Results, Screenshots, and Validation Evidence

> **Status:** `[PENDING REAL VM EXECUTION]` — Run [create-bugema-vm.ps1](../../scripts/hyperv/create-bugema-vm.ps1) on the Windows Hyper-V host, install Ubuntu 26.04 LTS, execute [bugema-workstation-setup.sh](../../scripts/admin/bugema-workstation-setup.sh) inside the VM, and commit the resulting screenshots and evidence logs before submitting the Pull Request.

| Deliverable | Expected Location | Verification Status |
| :--- | :--- | :--- |
| Hyper-V New VM Wizard Screenshot | [01-hyperv-vm-wizard.jpg](../installation/screenshots/01-hyperv-vm-wizard.jpg) | `CAPTURED (Student-provided)` |
| Hyper-V Running VM Summary Screenshot | [02-hyperv-vm-running.jpg](../installation/screenshots/02-hyperv-vm-running.jpg) | `CAPTURED (Student-provided)` |
| Installation Complete Desktop Screenshot | [05-ubuntu-install-complete.jpg](../installation/screenshots/05-ubuntu-install-complete.jpg) | `CAPTURED (Student-provided)` |
| Remaining Installer Screenshots (`02`–`04`, `06`) | `docs/installation/screenshots/` | `[PENDING]` |
| User Account Creation Screenshot (`sudo adduser john`) | [01-user-account-creation.jpg](evidence/01-user-account-creation.jpg) | `CAPTURED (Student-provided)` |
| Sudo Privileges & OS Release Screenshot | [02-sudo-and-os-release.jpg](evidence/02-sudo-and-os-release.jpg) | `CAPTURED (Student-provided)` |
| Hostname, Network & Updates Screenshot | [03-hostname-network-updates.jpg](evidence/03-hostname-network-updates.jpg) | `CAPTURED (Student-provided)` |
| Directories, Groups & Permissions Screenshot | [04-directories-groups-permissions.jpg](evidence/04-directories-groups-permissions.jpg) | `CAPTURED (Student-provided)` |
| APT Package Install & Remove Screenshot | [05-apt-install-remove.jpg](evidence/05-apt-install-remove.jpg) | `CAPTURED (Student-provided)` |
| OpenSSH, UFW & Connectivity Test Screenshot | [06-ssh-ufw-connectivity.jpg](evidence/06-ssh-ufw-connectivity.jpg) | `CAPTURED (Student-provided)` |
| Text Evidence Logs (`01`–`06` `.txt` via setup script) | `docs/administration/evidence/` | `[PENDING]` |

## 7. Challenges and Resolutions

- **Hyper-V Generation 2 Secure Boot for Linux:** Default Hyper-V Gen 2 VMs use the *Microsoft Windows* Secure Boot template, which blocks Ubuntu's signed bootloader. **Resolution:** Explicitly set `-SecureBootTemplate "MicrosoftUEFICertificateAuthority"` in [create-bugema-vm.ps1](../../scripts/hyperv/create-bugema-vm.ps1).
- **Firewall Lockout Risk During SSH Setup:** Enabling `ufw` before permitting SSH can terminate remote sessions. **Resolution:** Explicitly run `ufw allow OpenSSH` prior to `ufw --force enable`.
- `[Add any environment-specific challenges encountered during your actual VM run, e.g., ISO download speed, Hyper-V virtual switch configuration, or display resolution]`

## 8. Recommendations

1. Package the validated base setup scripts alongside automated Packer or preseed/cloud-init templates in future sprints to speed up Bugema Linux Alpha 0.1 builds.
2. Standardize `linux-cloud-tools-virtual` installation in Hyper-V lab builds to support Enhanced Session Mode and clipboard/resolution integration.
3. Enforce SSH key-only authentication (`PasswordAuthentication no`) for institutional server deployments once initial student lab onboarding is complete.

## 9. Acknowledgements and Assistance Disclosure

In accordance with the examination guidelines on academic transparency:

- **Bugema Linux Repository Documentation:** [README.md](../../README.md), [CONTRIBUTING.md](../../CONTRIBUTING.md), [ADR-001](../architecture/adr/ADR-001-ubuntu-2604-lts.md), [ADR-003](../architecture/adr/ADR-003-apt-deb-package-management.md), and [ADR-005](../architecture/adr/ADR-005-security-architecture.md) were referenced for project standards and architecture alignment.
- **Upstream Documentation:** Canonical Ubuntu Server/Desktop documentation and Microsoft Hyper-V PowerShell cmdlet reference.
- **AI Assistance:** An AI coding assistant was used to help structure the PowerShell/Bash automation scripts and documentation templates; all VM execution, testing, screenshots, and final verification were performed and reviewed independently by the student.
