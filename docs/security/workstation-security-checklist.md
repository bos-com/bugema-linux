# Bugema Linux Workstation Security Checklist

**Project:** Bugema Linux (`bos-com/bugema-linux`)  
**Reference Architecture:** [ADR-005: Defense-in-Depth Security Architecture](../architecture/adr/ADR-005-security-architecture.md) · [SECURITY.md](../../SECURITY.md)  
**Evaluated Host:** `LAB3-4-6` (`Kali GNU/Linux Rolling 2026.3`, WSL2 kernel `6.18.58.1-microsoft-standard-WSL2`)  
**Target Production Baseline:** Ubuntu 26.04 LTS (`amd64`) per [ADR-001](../architecture/adr/ADR-001-ubuntu-2604-lts.md)  
**Assessment Date:** 2026-12-09

---

## Purpose

This checklist provides a repeatable operational verification baseline for evaluating the security readiness of a Bugema Linux workstation prior to laboratory, student, or institutional deployment. Controls are mapped directly to the 11 defense-in-depth layers defined in [ADR-005](../architecture/adr/ADR-005-security-architecture.md).

## Status Legend

- `[x]` **Verified / Pass** — Control confirmed active on the evaluated workstation.
- `[ ]` **Gap / Action Required** — Control missing, inactive, or not applicable in current host environment (see [Security Evaluation Report](security-evaluation-report.md#5-identified-weaknesses-and-recommendations)).

---

## Layer 1–2: Hardware, Firmware, and Boot Process

| ID | Control | Verification Command / Method | Status | Notes on Evaluated Host (`LAB3-4-6`) |
|---|---|---|---|---|
| SEC-01 | UEFI Firmware & Secure Boot enabled | `mokutil --sb-state` | `[ ]` | WSL2 container virtualizes boot (`WSL_ROOT_INIT=1`); no UEFI/Secure Boot layer exposed inside guest. Required on Hyper-V Gen 2 / bare-metal Ubuntu 26.04 LTS. |
| SEC-02 | Bootloader (GRUB 2) integrity & restricted edit access | Inspect `/boot/grub/grub.cfg` permissions (`0400`) & superuser password | `[ ]` | Not present in WSL2 guest (`initrd=\initrd.img` managed by Windows host). Required on VM/bare-metal installs. |
| SEC-03 | Kernel LSM boot parameters active (`apparmor=1 security=apparmor`) | `cat /proc/cmdline` | `[ ]` | Absent in WSL2 `/proc/cmdline`; kernel AppArmor parameter reports `N`. |

## Layer 3: Operating-System Kernel & Mandatory Access Control (AppArmor)

| ID | Control | Verification Command / Method | Status | Notes on Evaluated Host (`LAB3-4-6`) |
|---|---|---|---|---|
| SEC-04 | `apparmor` and `apparmor-utils` packages installed | `dpkg -l apparmor apparmor-utils` | `[x]` | Installed (`4.1.8-2`); profiles populated under `/etc/apparmor.d/`. |
| SEC-05 | Kernel AppArmor LSM enabled and `securityfs` mounted | `cat /sys/module/apparmor/parameters/enabled` & `aa-status` | `[ ]` | **Critical gap:** kernel reports `N`; `aa-status` exits `3` (`apparmor filesystem is not mounted`); `apparmor.service` is disabled/inactive. |
| SEC-06 | Core service/browser profiles in `enforce` mode | `aa-status` | `[ ]` | Blocked by SEC-05 until kernel AppArmor LSM is activated. |

## Layer 4: Storage & Filesystem Permissions

| ID | Control | Verification Command / Method | Status | Notes on Evaluated Host (`LAB3-4-6`) |
|---|---|---|---|---|
| SEC-07 | `/etc/shadow` and `/etc/gshadow` restricted to `root:shadow` (`0640`) | `ls -l /etc/shadow /etc/gshadow` | `[x]` | Verified `-rw-r----- 1 root shadow`. |
| SEC-08 | `/etc/passwd` and `/etc/group` world-readable only (`0644`) | `ls -l /etc/passwd /etc/group` | `[x]` | Verified `-rw-r--r-- 1 root root`. |
| SEC-09 | `/etc/sudoers` mode `0440` (`root:root`) and `/etc/sudoers.d` clean | `ls -l /etc/sudoers && ls -la /etc/sudoers.d` | `[x]` | Verified `-r--r----- 1 root root`; no unauthorized drop-ins. |
| SEC-10 | Unprivileged account cannot read shadow or `0640` restricted files | `su -s /bin/sh nobody -c 'cat /etc/shadow'` | `[x]` | Verified denied in `FT-03`. |
| SEC-11 | Full-disk encryption (LUKS2) for portable/institutional laptops | `lsblk -f` | `[ ]` | Relies on host Windows storage/BitLocker in WSL2; LUKS2 required for physical Ubuntu 26.04 LTS laptops. |

## Layer 5: User Identity & Administrative Privileges

| ID | Control | Verification Command / Method | Status | Notes on Evaluated Host (`LAB3-4-6`) |
|---|---|---|---|---|
| SEC-12 | Single UID `0` account (`root`) with locked direct password (`L`) | `awk -F: '$3==0 {print $1}' /etc/passwd && passwd -S root` | `[x]` | Only `root` has UID `0`; password status is `L` (locked). |
| SEC-13 | Standard non-root user (`kali`) used for daily operations | `awk -F: '$3>=1000 && $3<65534 {print}' /etc/passwd` | `[x]` | Only `kali` (UID `1000`) has an interactive shell; system accounts use `nologin`/`false`/`sync`. |
| SEC-14 | No passwordless `NOPASSWD` sudo entries | `grep -rn NOPASSWD /etc/sudoers /etc/sudoers.d/` | `[x]` | Verified absent; `%sudo ALL=(ALL:ALL) ALL` requires password authentication. |
| SEC-15 | Password aging (`PASS_MAX_DAYS <= 90` or policy) & complexity (`pwquality`) | `grep PASS_MAX_DAYS /etc/login.defs` | `[ ]` | `PASS_MAX_DAYS` is `99999` and `PASS_MIN_DAYS` is `0`; `ENCRYPT_METHOD YESCRYPT` is strong, but aging/complexity policy should be hardened. |
| SEC-16 | Locale environment file `/etc/default/locale` present | `test -f /etc/default/locale` | `[ ]` | Missing; triggers `pam_env: Unable to open env file: /etc/default/locale` on `login`/`su`/`sudo`. |

## Layer 6: Applications & Network Services

| ID | Control | Verification Command / Method | Status | Notes on Evaluated Host (`LAB3-4-6`) |
|---|---|---|---|---|
| SEC-17 | Minimize listening network sockets | `ss -tulpn` | `[x]` | Only `10.255.255.254:53` (WSL DNS) and `127.0.0.1:323` / `[::1]:323` listening; no unexpected public listeners. |
| SEC-18 | Legacy insecure clients/protocols removed (`telnet`, `openssh-client-ssh1`) | `dpkg -l telnet openssh-client-ssh1` | `[ ]` | Both `openssh-client-ssh1` (`1:7.5p1-18`) and `telnet` (installed 2026-12-07 via `apt`) are present and should be removed on institutional images. |
| SEC-19 | OpenSSH server hardened (`PermitRootLogin no`, `PasswordAuthentication no`, `X11Forwarding no`) | `grep -RnvE '^(#|\s*$)' /etc/ssh/sshd_config /etc/ssh/sshd_config.d/` | `[ ]` | `openssh-server` is installed with `X11Forwarding yes` and no explicit hardening drop-in in `/etc/ssh/sshd_config.d/`; `/run/sshd` absent when stopped. |

## Layer 7: Network Firewall (UFW / nftables)

| ID | Control | Verification Command / Method | Status | Notes on Evaluated Host (`LAB3-4-6`) |
|---|---|---|---|---|
| SEC-20 | `ufw` installed, enabled, and active at boot | `ufw status verbose && systemctl is-enabled ufw` | `[x]` | `Status: active`, `ufw.service` enabled & `active (exited)`, backed by `nftables` (`table ip filter`, `table ip6 filter`). |
| SEC-21 | Default firewall policy `deny (incoming)`, `allow (outgoing)`, `disabled (routed)` | `ufw status verbose` | `[x]` | Verified active. |
| SEC-22 | Inbound administrative access rate-limited (`limit 22/tcp`) | `ufw status numbered` | `[x]` | `22/tcp LIMIT IN Anywhere` and `22/tcp (v6) LIMIT IN Anywhere (v6)` configured. |
| SEC-23 | Firewall logging enabled | `ufw status verbose` | `[x]` | `Logging: on (low)` verified. |

## Layer 8–9: Package Repositories & Automatic Security Updates

| ID | Control | Verification Command / Method | Status | Notes on Evaluated Host (`LAB3-4-6`) |
|---|---|---|---|---|
| SEC-24 | Package repositories GPG-signed (`Signed-By`) | `cat /etc/apt/sources.list.d/*` | `[x]` | Signed with `/usr/share/keyrings/kali-archive-keyring.gpg`. |
| SEC-25 | Repository transport uses HTTPS or verified local mirror | `grep -R URIs /etc/apt/` | `[ ]` | Uses plaintext `http://http.kali.org/kali/`; switch to `https://` (or signed local Ubuntu mirror per ADR-003/ADR-004). |
| SEC-26 | `unattended-upgrades` installed and configured (`20auto-upgrades`) | `cat /etc/apt/apt.conf.d/20auto-upgrades` | `[x]` | Daily list update, download, autoclean (`7`), and unattended-upgrade (`1`) configured. |
| SEC-27 | Security update timers enabled & dry-run succeeds | `systemctl list-timers apt-daily* && unattended-upgrades --dry-run` | `[x]` | Both `apt-daily.timer` and `apt-daily-upgrade.timer` active; dry-run exits `0` (`upgrade result: True`). |

## Layer 10–11: Logging, Monitoring, and Administrative Processes

| ID | Control | Verification Command / Method | Status | Notes on Evaluated Host (`LAB3-4-6`) |
|---|---|---|---|---|
| SEC-28 | `systemd-journald` active and journal integrity verified | `systemctl is-active systemd-journald && journalctl --verify` | `[x]` | Verified PASS in `FT-06`. |
| SEC-29 | Zero failed `systemd` units in normal operation | `systemctl --failed` | `[ ]` | `tpm-udev.path` and `tpm-udev.service` failed (missing vTPM in WSL2), leaving system in `degraded` state. |
| SEC-30 | Secrets excluded from repository & evidence logs (`SECURITY.md` §4 & §13) | Review `docs/security/evidence/*` | `[x]` | Only `passwd -Sa` status metadata captured; zero hashes, keys, or tokens committed. |
| SEC-31 | Automated security/QA scripts syntax-checked and peer-reviewable via PR | `bash -n scripts/security/*.sh tests/*.sh` | `[x]` | Both scripts pass `bash -n` and capture reproducible evidence. |
