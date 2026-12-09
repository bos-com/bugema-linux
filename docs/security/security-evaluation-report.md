# Bugema Linux Workstation Security Evaluation & QA Report

**Project:** Bugema Linux (`https://github.com/bos-com/bugema-linux`)  
**Course:** Open Source Systems — Linux Security, Testing and Quality Assurance  
**Branch:** `test/workstation-security-qa`  
**Evaluation Date:** 2026-12-09  
**Automation Script:** [configure-and-audit-workstation.sh](../../scripts/security/configure-and-audit-workstation.sh)  
**QA Test Suite:** [workstation_qa_tests.sh](../../tests/workstation_qa_tests.sh)

---

## 1. Executive Summary

This report evaluates the security posture and operational readiness of a local Linux workstation against Bugema Linux's documented security architecture ([ADR-005](../architecture/adr/ADR-005-security-architecture.md) and [SECURITY.md](../../SECURITY.md)). Security controls were audited and hardened where missing—specifically installing and enabling UFW firewalling, configuring `unattended-upgrades`, installing AppArmor userspace utilities, auditing user privileges/logs, and executing six automated functional QA tests.

> **Important Environment Disclosure:** The examined workstation (`LAB3-4-6`) is a local WSL2 instance running **`Kali GNU/Linux Rolling` (`2026.3`)** on kernel `6.18.58.1-microsoft-standard-WSL2` ([01-system-identity.txt](evidence/01-system-identity.txt)). Bugema Linux [ADR-001](../architecture/adr/ADR-001-ubuntu-2604-lts.md) specifies **Ubuntu 26.04 LTS (`amd64`)** on bare-metal or VM with UEFI Secure Boot and GRUB 2. All findings and evidence below reflect verbatim observations from `LAB3-4-6`, and the platform divergence itself is documented as a primary architectural gap.

---

## 2. Examination of Bugema Linux Security Architecture (Activity 1)

Review of the repository's core documentation established the following baseline requirements:

1. **Defense-in-Depth Model ([ADR-005](../architecture/adr/ADR-005-security-architecture.md)):** Security controls must span 11 layers—UEFI firmware / Secure Boot, GRUB 2, Linux kernel, `systemd`, AppArmor MAC, user accounts & least privilege, applications/services, UFW/`nftables`, package repositories, automatic updates, and logging/monitoring—relying on established upstream Linux technologies rather than custom security mechanisms.
2. **Base Platform & Packaging ([ADR-001](../architecture/adr/ADR-001-ubuntu-2604-lts.md), [ADR-003](../architecture/adr/ADR-003-apt-deb-package-management.md)):** Ubuntu 26.04 LTS (`amd64`) using signed `.deb` packages via `dpkg` and `APT`, verifying provenance, integrity, and prioritizing timely security updates.
3. **Offline-First Resilience ([ADR-004](../architecture/adr/ADR-004-offline-first-architecture.md)):** Workstations must remain functional during campus connectivity outages and synchronize security updates via local APT caches/mirrors when available.
4. **Governance & Secret Hygiene ([SECURITY.md](../../SECURITY.md)):** Prohibits committing credentials, password hashes, private keys, or sensitive institutional data to Git, and mandates security testing (permission, package, network, and configuration reviews) prior to release.

---

## 3. Security Configuration & Audit Evidence (Activities 2–6)

All commands were executed via [configure-and-audit-workstation.sh](../../scripts/security/configure-and-audit-workstation.sh) with sanitized, verbatim logs stored in [docs/security/evidence/](evidence/).

### 3.1 UFW Firewall Configuration (Activity 2)

- **Evidence:** [02-ufw-firewall.txt](evidence/02-ufw-firewall.txt)
- **Baseline Gap:** `ufw` was not installed on the workstation initially (only `nftables` userspace libraries were present).
- **Applied Configuration:**
  - Installed `ufw` (`0.36.2-10`) and `iptables` (`1.8.13-1`, using `iptables-nft` backend).
  - Set default policies: `deny (incoming)`, `allow (outgoing)`, `disabled (routed)`.
  - Added rate-limited SSH rule: `ufw limit 22/tcp comment 'Rate-limited SSH access'` (covers IPv4 and IPv6).
  - Enabled firewall logging (`Logging: on (low)`) and activated `ufw.service` (`active (exited)`, enabled at startup).
- **Verification:** `ufw status verbose` confirms `Status: active`, and `nft list tables` confirms active `table ip filter` and `table ip6 filter` chains.

### 3.2 User Accounts & Administrative Privileges (Activity 3)

- **Evidence:** [03-users-and-privileges.txt](evidence/03-users-and-privileges.txt)
- **Findings:**
  - **UID `0` & Interactive Accounts:** Only `root` (`UID 0`) and `kali` (`UID 1000`, `/bin/bash`) have interactive shells; all service accounts use `nologin`, `false`, or `sync`.
  - **Password Status (`passwd -Sa`):** `root` is locked (`L`); `kali` has an active password (`P`, set `2026-12-07`); `ENCRYPT_METHOD YESCRYPT` is configured in `/etc/login.defs`.
  - **Privileged Groups & Sudoers:** Only `kali` is a member of `sudo` (`gid 27`) and `adm` (`gid 4`). `/etc/sudoers` enforces `Defaults secure_path="/usr/sbin:/usr/bin:/sbin:/bin"` and `%sudo ALL=(ALL:ALL) ALL` (no `NOPASSWD` rules; `/etc/sudoers.d/` is empty).
  - **File Permissions:** `/etc/shadow` (`0640 root:shadow`), `/etc/gshadow` (`0640 root:shadow`), `/etc/sudoers` (`0440 root:root`), `/etc/passwd` (`0644 root:root`), `/etc/group` (`0644 root:root`).
  - **Gap Observed:** `/etc/login.defs` specifies `PASS_MAX_DAYS 99999` and `PASS_MIN_DAYS 0` (no password expiration or rotation policy).

### 3.3 Automatic Security Updates (Activity 4)

- **Evidence:** [04-automatic-updates.txt](evidence/04-automatic-updates.txt)
- **Baseline Gap:** `unattended-upgrades` was not installed.
- **Applied Configuration:**
  - Installed `unattended-upgrades` (`2.13`) and `apt-listchanges` (`4.8+nmu3`).
  - Configured `/etc/apt/apt.conf.d/20auto-upgrades` (`Update-Package-Lists "1"`, `Download-Upgradeable-Packages "1"`, `AutocleanInterval "7"`, `Unattended-Upgrade "1"`).
  - Created `/etc/apt/apt.conf.d/51bugema-security-updates` supporting both Ubuntu `${distro_codename}-security` and Debian/Kali security/snapshot origins, with `AutoFixInterruptedDpkg "true"`, `MinimalSteps "true"`, `Remove-Unused-Kernel-Packages "true"`, `Remove-Unused-Dependencies "true"`, and `Automatic-Reboot "false"`.
  - Enabled `apt-daily.timer`, `apt-daily-upgrade.timer`, and `unattended-upgrades.service` (`active (running)`).
- **Verification:** `unattended-upgrades --dry-run --debug` exited `0` (`InstCount=0 DelCount=0 BrokenCount=0`, `upgrade result: True All upgrades installed`).

### 3.4 AppArmor Status & Profiles (Activity 5)

- **Evidence:** [05-apparmor-status.txt](evidence/05-apparmor-status.txt)
- **Findings:**
  - Installed `apparmor` (`4.1.8-2`) and `apparmor-utils` (`4.1.8-2`). Over 100 profiles were installed into `/etc/apparmor.d/` (including `firefox`, `chromium`, `unix-chkpwd`, `unprivileged_userns`, `usr.bin.tcpdump`, `Xorg`).
  - **Critical Gap:** `/sys/module/apparmor/parameters/enabled` returns **`N`**, `/sys/kernel/security` is empty, `apparmor.service` is `disabled` / `inactive (dead)`, and `aa-status` exits `3` (`apparmor filesystem is not mounted. apparmor module is loaded.`). Because the WSL2 boot cmdline (`cat /proc/cmdline`) omits `apparmor=1 security=apparmor`, Mandatory Access Control is **not enforced** at runtime.

### 3.5 System Logs, Failed Units & Network Exposure (Activity 6)

- **Evidence:** [06-system-logs-audit.txt](evidence/06-system-logs-audit.txt) · [07-network-ports-ssh.txt](evidence/07-network-ports-ssh.txt)
- **Key Log Observations:**
  - **Failed Systemd Units:** `tpm-udev.path` and `tpm-udev.service` consistently fail at boot (`start-limit-hit`) because WSL2 does not present a hardware/virtual TPM device, placing `systemd` in `degraded` state.
  - **Repeated PAM Locale Errors:** Every `login`, `su`, and `sudo` session logs `pam_env: Unable to open env file: /etc/default/locale`.
  - **Kernel & WSL Host Messages:** `misc dxg: dxgk: ... Ioctl failed: -22`, `PCI: Fatal: No config space access function found`, `WSL (159) ERROR: CheckConnection: getaddrinfo() failed: -3` (transient startup DNS failure), and `TCP: eth0: Driver has suspect GRO implementation`.
  - **Authentication & Package Audit Trail:** Two historical failed `sudo` password attempts (`Dec 07 12:25:24` and `Dec 07 16:40:44` for `user=kali`), and prior `sudo apt install` commands including `telnet`, `seclists`, `gobuster`, and `hydra` on `Dec 07`. Zero SSH brute-force entries (`journalctl -u ssh -u sshd` empty; SSH daemon not actively listening).
  - **Listening Sockets (`ss -tulpn`):** Only `10.255.255.254:53` (TCP/UDP DNS) and `127.0.0.1:323` / `[::1]:323` (UDP chrony/NTP local).
  - **OpenSSH Audit:** `openssh-server` (`1:10.4p1-5`) and legacy `openssh-client-ssh1` (`1:7.5p1-18`) are installed; `/etc/ssh/sshd_config` sets `X11Forwarding yes` and relies on implicit defaults without explicit `PermitRootLogin no` / `PasswordAuthentication no` hardening; `sshd -T` reports `Missing privilege separation directory: /run/sshd` while the daemon is stopped.

---

## 4. Functional QA Test Outcomes (Activities 8–9)

Six automated tests were executed using [workstation_qa_tests.sh](../../tests/workstation_qa_tests.sh) (full details in [workstation-qa-test-plan.md](../testing/workstation-qa-test-plan.md) and raw output in [qa-test-run.txt](../testing/evidence/qa-test-run.txt)):

- **`FT-01` Networking & Firewall:** **PASS** — `eth0` UP, gateway `172.21.64.1`, DNS resolution OK, UFW active.
- **`FT-02` Package Management (APT/dpkg):** **PASS** — `apt-get check` clean; `hello` installed, verified via `dpkg -V`, and removed cleanly.
- **`FT-03` Permissions & Privilege Isolation:** **PASS** — `/etc/shadow` (`640:root:shadow`), `/etc/sudoers` (`440:root:root`), `2770` setgid directory verified, `nobody` denied access.
- **`FT-04` Automatic Security Updates:** **PASS** — `20auto-upgrades` configured, `apt-daily-upgrade.timer` enabled, `--dry-run` exited `0`.
- **`FT-05` System Operation & AppArmor MAC:** **WARN** — Disk usage `1%` (healthy), but `2` failed systemd units (`tpm-udev`) and AppArmor kernel `N`.
- **`FT-06` System Logging & Audit Trail:** **PASS** — `systemd-journald` active and `journalctl --verify` passed.

**Summary:** `5 PASS`, `1 WARN`, `0 FAIL`.

---

## 5. Identified Weaknesses and Recommendations

| ID | Severity | Identified Weakness | Evidence | Recommendation |
|---|---|---|---|---|
| **W-01** | **Critical** | **AppArmor MAC inactive in kernel (`enabled = N`)** — Leaves applications unconfined despite profiles in `/etc/apparmor.d/`, violating ADR-005. | [05-apparmor-status.txt](evidence/05-apparmor-status.txt) | For WSL2 testing, add `kernelCommandLine = apparmor=1 security=apparmor` under `[wsl2]` in Windows `%UserProfile%\.wslconfig`, restart WSL (`wsl --shutdown`), and run `systemctl enable --now apparmor`. For production Bugema Linux, deploy on Ubuntu 26.04 LTS VM/bare-metal where AppArmor is enabled by default. |
| **W-02** | **High** | **Base Distribution & Firmware Drift** — Host runs `Kali GNU/Linux Rolling` on WSL2 without UEFI Secure Boot, GRUB 2, or LUKS2, and carries offensive tools (`hydra`, `gobuster`, `seclists`) by default instead of scoped `bugema-security` profiles. | [01-system-identity.txt](evidence/01-system-identity.txt), [06-system-logs-audit.txt](evidence/06-system-logs-audit.txt) | Standardize student and lab workstations on **Ubuntu 26.04 LTS (`amd64`)** (Hyper-V Gen 2 with Secure Boot or bare-metal) per ADR-001, separating general academic images from isolated cybersecurity lab VMs. |
| **W-03** | **Medium** | **Unencrypted & Legacy Network Software + Unhardened OpenSSH Defaults** — `telnet` client and `openssh-client-ssh1` are installed; `sshd_config` keeps `X11Forwarding yes` and lacks explicit `PermitRootLogin no` and `PasswordAuthentication no`. | [06-system-logs-audit.txt](evidence/06-system-logs-audit.txt#L101), [07-network-ports-ssh.txt](evidence/07-network-ports-ssh.txt#L26-L48) | Purge `telnet` and `openssh-client-ssh1` (`apt purge telnet openssh-client-ssh1`); add `/etc/ssh/sshd_config.d/99-bugema-hardening.conf` enforcing `PermitRootLogin no`, `PasswordAuthentication no`, `PubkeyAuthentication yes`, `X11Forwarding no`, and `MaxAuthTries 3`. |
| **W-04** | **Medium** | **Plaintext HTTP APT Mirror** — APT sources use `http://http.kali.org/kali/` rather than HTTPS, exposing package metadata/download traffic on shared campus networks. | [04-automatic-updates.txt](evidence/04-automatic-updates.txt#L36) | Configure `https://` transport (`apt-transport-https` / HTTPS mirror URIs) and deploy a signed local campus APT mirror/cache as planned in ADR-003/ADR-004. |
| **W-05** | **Medium** | **Systemd `degraded` State & Missing `/etc/default/locale`** — `tpm-udev` fails in WSL2; missing `/etc/default/locale` triggers recurring `pam_env` errors on every login/sudo; `openssh-client-gssapi` triggers dependency warning in `unattended-upgrades --dry-run`. | [04-automatic-updates.txt](evidence/04-automatic-updates.txt#L80), [06-system-logs-audit.txt](evidence/06-system-logs-audit.txt#L8-L60) | Create `/etc/default/locale` (`LANG=C.UTF-8`), mask `tpm-udev.path`/`tpm-udev.service` only on non-TPM WSL2 guests (`systemctl mask tpm-udev.path tpm-udev.service`), and align `openssh-client` / `openssh-client-gssapi` versions via `apt full-upgrade`. |
| **W-06** | **Low** | **Missing Password Aging/Complexity & Power Check Tooling** — `PASS_MAX_DAYS` is `99999` without `libpam-pwquality`; `powermgmt-base` is absent (causing `unattended-upgrades` to skip battery checks on laptops). | [03-users-and-privileges.txt](evidence/03-users-and-privileges.txt#L75), [04-automatic-updates.txt](evidence/04-automatic-updates.txt#L71) | Enforce `libpam-pwquality` and institutional password policy in `/etc/login.defs`, and include `powermgmt-base` in Bugema Linux laptop profiles. |

---

## 6. Deliverables Index & Evidence Screenshots

- **Security Configuration & Audit Script:** [scripts/security/configure-and-audit-workstation.sh](../../scripts/security/configure-and-audit-workstation.sh)
- **Screenshot Renderer:** [scripts/security/render_evidence_screenshots.py](../../scripts/security/render_evidence_screenshots.py)
- **Functional QA Test Suite:** [tests/workstation_qa_tests.sh](../../tests/workstation_qa_tests.sh)
- **Workstation Security Checklist:** [docs/security/workstation-security-checklist.md](workstation-security-checklist.md)
- **Test Plan & Test Results:** [docs/testing/workstation-qa-test-plan.md](../testing/workstation-qa-test-plan.md) & [docs/testing/evidence/qa-test-run.txt](../testing/evidence/qa-test-run.txt)
- **Weaknesses & Recommendations:** Section 5 above

| Evidence Area | Text Log | Terminal Screenshot |
|---|---|---|
| Workstation Identity & Baseline | [01-system-identity.txt](evidence/01-system-identity.txt) | ![System Identity](screenshots/01-system-identity.png) |
| UFW Firewall Configuration | [02-ufw-firewall.txt](evidence/02-ufw-firewall.txt) | ![UFW Firewall](screenshots/02-ufw-firewall.png) |
| User Accounts & Sudo Privileges | [03-users-and-privileges.txt](evidence/03-users-and-privileges.txt) | ![Users and Privileges](screenshots/03-users-and-privileges.png) |
| Automatic Security Updates | [04-automatic-updates.txt](evidence/04-automatic-updates.txt) | ![Automatic Updates](screenshots/04-automatic-updates.png) |
| AppArmor Status & Profiles | [05-apparmor-status.txt](evidence/05-apparmor-status.txt) | ![AppArmor Status](screenshots/05-apparmor-status.png) |
| System Logs & Failed Units | [06-system-logs-audit.txt](evidence/06-system-logs-audit.txt) | ![System Logs Audit](screenshots/06-system-logs-audit.png) |
| Network Sockets & OpenSSH | [07-network-ports-ssh.txt](evidence/07-network-ports-ssh.txt) | ![Network Ports and SSH](screenshots/07-network-ports-ssh.png) |
