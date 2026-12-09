# Bugema Linux Workstation QA Test Plan and Results

**Project:** Bugema Linux (`bos-com/bugema-linux`)  
**Task:** Practical Examination — Linux Security, Testing and Quality Assurance (Activities 8 & 9)  
**Test Suite Script:** [workstation_qa_tests.sh](../../tests/workstation_qa_tests.sh)  
**Verbatim Test Output:** [qa-test-run.txt](evidence/qa-test-run.txt)  
**Execution Date:** `2026-12-09T20:36:30+03:00`

---

## 1. Objective

Validate the functional readiness, security control enforcement, package lifecycle reliability, permission isolation, automated update behavior, and operational health of the evaluated Linux workstation using an automated, repeatable Bash test suite (`tests/workstation_qa_tests.sh`).

## 2. Test Environment

| Attribute | Observed Value |
|---|---|
| Hostname | `LAB3-4-6` |
| Distribution | `Kali GNU/Linux Rolling` (`2026.3`, `ID=kali`, `ID_LIKE=debian`) |
| Kernel | `6.18.58.1-microsoft-standard-WSL2` (`x86_64`) |
| Virtualization | `wsl` (WSL2 container) |
| Init System | `systemd` (`degraded` due to `tpm-udev` units) |
| Reference Target | Ubuntu 26.04 LTS (`amd64`) per [ADR-001](../architecture/adr/ADR-001-ubuntu-2604-lts.md) |

> **Environment Note:** Per the student workstation environment available during examination, tests were executed on the local WSL2 `kali-linux` Debian-derivative terminal. Differences from a native Ubuntu 26.04 LTS VM (such as AppArmor kernel parameters and `tpm-udev`) are explicitly surfaced in `FT-05` rather than masked.

---

## 3. Test Plan & Executed Test Cases

### FT-01: Networking & Firewall Verification

- **Domain:** Networking & Host Firewall
- **Preconditions:** Workstation has active virtual Ethernet interface (`eth0`) and UFW configured by [configure-and-audit-workstation.sh](../../scripts/security/configure-and-audit-workstation.sh).
- **Procedure:**
  1. Check `ip -brief link show up` for a non-loopback UP interface.
  2. Verify default route via `ip route show default`.
  3. Test DNS resolution via `getent hosts http.kali.org` (or `archive.ubuntu.com`).
  4. Verify `ufw status` reports `Status: active`.
- **Expected Result:** Interface UP, default gateway present, DNS resolves, and UFW reports `Status: active`.
- **Observed Result:** Default gateway `172.21.64.1`, DNS resolution succeeded (`1`), UFW `Status: active`.
- **Status:** **PASS**

### FT-02: Package Management & Integrity (APT/dpkg)

- **Domain:** Package Management ([ADR-003](../architecture/adr/ADR-003-apt-deb-package-management.md))
- **Preconditions:** APT cache updated (`apt-get update`).
- **Procedure:**
  1. Run `apt-get check` to validate dependency integrity across the package database.
  2. Install lightweight package `hello` (`preinstalled=0`) non-interactively via `apt-get install -y -qq hello`.
  3. Confirm binary presence (`command -v hello`) and verify installed file checksums/metadata via `dpkg -V hello`.
  4. Remove the test package via `apt-get remove -y -qq hello` to leave the workstation clean.
- **Expected Result:** `apt-get check` exits `0`; `hello` installs, passes `dpkg -V`, and removes cleanly with exit `0`.
- **Observed Result:** `apt-get check : 1 (1=ok)`, `dpkg/apt cycle : 1 (1=ok, package=hello, preinstalled=0)`.
- **Status:** **PASS**

### FT-03: Permissions & Privilege Isolation

- **Domain:** Filesystem Permissions & Least Privilege ([ADR-005](../architecture/adr/ADR-005-security-architecture.md))
- **Preconditions:** Standard authentication files exist; `nobody` unprivileged account exists.
- **Procedure:**
  1. Verify `/etc/shadow` permissions match `640:root:shadow` (or `600`) and `/etc/sudoers` matches `440:root:root`.
  2. Confirm unprivileged user `nobody` is denied read access to `/etc/shadow`.
  3. Create temporary directory `/tmp/bugema-qa-perm.XXXXXX` with mode `2770` (setgid) and file `secret.txt` with mode `0640`, verify `nobody` cannot read `secret.txt`, verify `stat -c '%a'` returns `2770`, and clean up temporary directory.
- **Expected Result:** Auth files strictly restricted; `nobody` denied access to both `/etc/shadow` and `0640` file; setgid mode equals `2770`.
- **Observed Result:** `/etc/shadow perms : 640:root:shadow`, `/etc/sudoers perms: 440:root:root`, `nobody read shadow: 0`, `nobody read 0640 : 0`, `setgid dir mode : 2770`.
- **Status:** **PASS**

### FT-04: Automatic Security Updates

- **Domain:** Patch & Update Readiness ([ADR-005](../architecture/adr/ADR-005-security-architecture.md))
- **Preconditions:** `unattended-upgrades` installed and `/etc/apt/apt.conf.d/20auto-upgrades` configured.
- **Procedure:**
  1. Confirm `/etc/apt/apt.conf.d/20auto-upgrades` exists.
  2. Verify `systemctl is-enabled apt-daily-upgrade.timer` exits `0`.
  3. Execute `unattended-upgrades --dry-run` and verify exit code `0`.
- **Expected Result:** Config present, daily upgrade timer enabled, and dry-run completes cleanly with exit `0`.
- **Observed Result:** `Config exists : yes`, `Upgrade timer : 1 (1=enabled)`, `Dry-run status : 1 (1=exit 0)`.
- **Status:** **PASS**

### FT-05: System Operation, Resources & AppArmor MAC

- **Domain:** Operational Health & Kernel Mandatory Access Control
- **Preconditions:** `systemd` active and `apparmor` userspace installed.
- **Procedure:**
  1. Check root filesystem utilization (`df -P /`) is `< 85%`.
  2. Count failed systemd units (`systemctl --failed --no-legend | wc -l`).
  3. Inspect `/sys/module/apparmor/parameters/enabled`.
- **Expected Result:** Disk usage `< 85%`, `0` failed units, and AppArmor kernel LSM `Y`.
- **Observed Result:** `Root disk usage: 1%`, `Failed units : 2` (`tpm-udev.path`, `tpm-udev.service`), `AppArmor kernel: N`.
- **Status:** **WARN** (Resource health passes, but 2 failed vTPM units and disabled kernel AppArmor LSM require remediation.)

### FT-06: System Logging & Audit Trail

- **Domain:** Logging & Monitoring ([ADR-005](../architecture/adr/ADR-005-security-architecture.md))
- **Preconditions:** `systemd-journald` running.
- **Procedure:**
  1. Verify `systemctl is-active systemd-journald` returns `active`.
  2. Run `journalctl --verify` to validate binary journal integrity.
- **Expected Result:** `journald` active and journal verification exits `0`.
- **Observed Result:** `journald active: 1`, `journal verify : 1`.
- **Status:** **PASS**

---

## 4. Test Execution Summary

| Test ID | Functional Area | Result | Evidence |
|---|---|---|---|
| `FT-01` | Networking & Firewall | **PASS** | [qa-test-run.txt](evidence/qa-test-run.txt#L9-L13) |
| `FT-02` | Package Management (APT/dpkg) | **PASS** | [qa-test-run.txt](evidence/qa-test-run.txt#L15-L18) |
| `FT-03` | Permissions & Privilege Isolation | **PASS** | [qa-test-run.txt](evidence/qa-test-run.txt#L20-L26) |
| `FT-04` | Automatic Security Updates | **PASS** | [qa-test-run.txt](evidence/qa-test-run.txt#L28-L32) |
| `FT-05` | System Operation & AppArmor MAC | **WARN** | [qa-test-run.txt](evidence/qa-test-run.txt#L34-L38) |
| `FT-06` | System Logging & Audit Trail | **PASS** | [qa-test-run.txt](evidence/qa-test-run.txt#L40-L43) |
| **Total** | **6 Functional Tests** | **5 PASS, 1 WARN, 0 FAIL** | Exit Code `0` |

### Execution Screenshot

![Workstation Functional QA Test Run](screenshots/01-qa-test-run.png)

---

## 5. Proposed QA & Testing Improvements

1. **Enforce strict AppArmor gate in production CI/VM QA:** Upgrade `FT-05` from `WARN` to `FAIL` when running against the target Ubuntu 26.04 LTS VM/ISO build so no Bugema Linux release ships without active AppArmor enforcement.
2. **Add negative firewall & SSH policy tests:** Extend `FT-01` with an automated port-probe check (e.g., verifying a blocked local test listener cannot be reached externally when UFW `deny incoming` is active) and `sshd -T` policy assertions (`PermitRootLogin no`, `PasswordAuthentication no`).
3. **Add offline APT cache test (ADR-004):** Add a test case validating package installation from a local `.deb` cache/mirror when external network access is disabled, matching Bugema Linux's offline-first requirement.
4. **Integrate `shellcheck` & `bats` in GitHub Actions:** Add a CI workflow checking all `scripts/` and `tests/` files with `bash -n` and `shellcheck` on every Pull Request.
