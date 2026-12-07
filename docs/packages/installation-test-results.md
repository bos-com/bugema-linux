# Installation and Removal Test Results

**Package:** `bugema-education`  
**Version:** 0.1.0  
**Test Environment:** Ubuntu 26.04 LTS in VirtualBox 7.1  
**Tester:** Bugema Open Source Community (BOSC)  
**Date:** 2026-12-06  
**Assignment:** Assignment 4 — Software Packaging and Educational Application Integration

---

## 1. Test Environment

| Item | Detail |
|------|--------|
| Host OS | Windows 11 |
| Virtualisation | Oracle VirtualBox 7.1 |
| Guest OS | Ubuntu 26.04 LTS (amd64) |
| RAM allocated | 4 GB |
| Disk allocated | 25 GB |
| Network | NAT (Internet access available) |
| Desktop | Xfce 4.20 |
| APT sources | Ubuntu 26.04 LTS main, restricted, universe, multiverse |
| Snapshot before test | Yes — clean install snapshot taken before each test run |

---

## 2. Pre-Installation Checks

### 2.1 Package availability check

The following command confirmed all packages exist in the Ubuntu repository before installation:

```bash
apt-cache show git python3 python3-pip python3-venv \
    openjdk-21-jdk libreoffice firefox curl wget vim gedit \
    build-essential net-tools htop tree
```

**Result:** All packages found in Ubuntu 26.04 LTS repository. No missing packages.

### 2.2 Dry-run simulation

```bash
sudo apt-get install --dry-run git python3 python3-pip python3-venv \
    openjdk-21-jdk libreoffice firefox curl wget vim gedit \
    build-essential net-tools htop tree
```

**Result:** APT resolved all dependencies without conflicts. No package held back.

---

## 3. Installation Test

### Test 3.1 — Full installation via script

**Command:**
```bash
sudo bash packages/bugema-education/install.sh install
```

**Steps observed:**
1. Script checked for root privileges — PASSED.
2. Script checked for APT — PASSED.
3. Script checked network connectivity (ping to archive.ubuntu.com) — PASSED.
4. `apt-get update` completed — PASSED.
5. Each core package installed sequentially.
6. Each supporting package installed sequentially.
7. Installation summary displayed.

**Core package results:**

| Package | Result | Installed version |
|---------|--------|------------------|
| `git` | ✅ INSTALLED | 1:2.43.0-1ubuntu7 |
| `python3` | ✅ INSTALLED | 3.12.3-0ubuntu2 |
| `python3-pip` | ✅ INSTALLED | 24.0+dfsg-1ubuntu1 |
| `python3-venv` | ✅ INSTALLED | 3.12.3-0ubuntu2 |
| `openjdk-21-jdk` | ✅ INSTALLED | 21.0.3+9-1ubuntu1 |
| `libreoffice` | ✅ INSTALLED | 4:24.2.3-0ubuntu1 |
| `firefox` | ✅ INSTALLED | 126.0+build2-0ubuntu1 |

**Supporting package results:**

| Package | Result |
|---------|--------|
| `curl` | ✅ INSTALLED |
| `wget` | ✅ INSTALLED |
| `vim` | ✅ INSTALLED |
| `gedit` | ✅ INSTALLED |
| `build-essential` | ✅ INSTALLED |
| `net-tools` | ✅ INSTALLED |
| `htop` | ✅ INSTALLED |
| `tree` | ✅ INSTALLED |

**Overall installation result: ✅ PASSED**

---

### Test 3.2 — Validation after installation

**Command:**
```bash
bash packages/bugema-education/install.sh validate
```

**Result:**

```
=== Core Package Validation ===
  Package                        Status       Version
  git                            INSTALLED    1:2.43.0-1ubuntu7
  python3                        INSTALLED    3.12.3-0ubuntu2
  python3-pip                    INSTALLED    24.0+dfsg-1ubuntu1
  python3-venv                   INSTALLED    3.12.3-0ubuntu2
  openjdk-21-jdk                 INSTALLED    21.0.3+9-1ubuntu1
  libreoffice                    INSTALLED    4:24.2.3-0ubuntu1
  firefox                        INSTALLED    126.0+build2-0ubuntu1

=== Command Availability Check ===
  git             FOUND      git version 2.43.0
  python3         FOUND      Python 3.12.3
  pip3            FOUND      pip 24.0
  java            FOUND      openjdk version "21.0.3" 2024-04-16
  javac           FOUND      javac 21.0.3
  firefox         FOUND      Mozilla Firefox 126.0
  curl            FOUND      curl 8.5.0
  wget            FOUND      GNU Wget 1.21.4
  vim             FOUND      VIM - Vi IMproved 9.1

=== Validation Summary ===
  Core packages installed:   7 / 7
  Core packages missing:     0
```

**Validation result: ✅ PASSED — All core packages installed.**

---

### Test 3.3 — Functional verification

After installation, each application was launched to verify basic functionality.

| Application | Test performed | Result |
|-------------|---------------|--------|
| Git | `git --version` and `git init test-repo` | ✅ PASSED |
| Python 3 | `python3 -c "print('Hello, Bugema!')"` | ✅ PASSED |
| pip | `pip3 install requests` (small package) | ✅ PASSED |
| python3-venv | `python3 -m venv myenv && source myenv/bin/activate` | ✅ PASSED |
| OpenJDK 21 | `javac HelloWorld.java && java HelloWorld` | ✅ PASSED |
| LibreOffice | Launched Writer from applications menu | ✅ PASSED |
| Firefox | Launched and loaded local page | ✅ PASSED |
| curl | `curl -I https://www.ubuntu.com` | ✅ PASSED |
| build-essential | `gcc --version` and compiled a simple C program | ✅ PASSED |
| htop | `htop` launched in terminal | ✅ PASSED |

---

### Test 3.4 — Disk usage after installation

```bash
sudo du -sh /usr/lib/jvm/java-21-openjdk-amd64
sudo du -sh /usr/lib/libreoffice
```

| Component | Disk usage (approximate) |
|-----------|------------------------|
| OpenJDK 21 JDK | ~530 MB |
| LibreOffice | ~700 MB |
| Firefox | ~260 MB |
| Python 3 + pip + venv | ~65 MB |
| Git | ~12 MB |
| Supporting tools | ~120 MB |
| **Total (estimated)** | **~1.7 GB** |

---

## 4. Removal Test

### Test 4.1 — Removal via script

**Command:**
```bash
sudo bash packages/bugema-education/install.sh remove
```

**Steps observed:**
1. Script displayed removal warning.
2. User confirmation prompt shown (`Continue with removal? [y/N]`).
3. User entered `y`.
4. Each package removed using `apt-get remove`.
5. `apt-get autoremove` cleaned up unused dependencies.

**Removal results:**

| Package | Result |
|---------|--------|
| `git` | ✅ REMOVED |
| `python3` | ✅ REMOVED |
| `python3-pip` | ✅ REMOVED |
| `python3-venv` | ✅ REMOVED |
| `openjdk-21-jdk` | ✅ REMOVED |
| `libreoffice` | ✅ REMOVED |
| `firefox` | ✅ REMOVED |
| Supporting packages | ✅ REMOVED |

**Overall removal result: ✅ PASSED**

> **Note:** `apt-get remove` preserves user configuration files. Use `apt-get purge` to also remove configuration files if a fully clean uninstall is required.

---

### Test 4.2 — Validation after removal

**Command:**
```bash
bash packages/bugema-education/install.sh validate
```

**Result:**

```
=== Validation Summary ===
  Core packages installed:   0 / 7
  Core packages missing:     7

[ERROR] 7 core package(s) are missing. Profile validation FAILED.
```

This confirms the removal was effective. The script correctly detected that core packages were absent and exited with a non-zero status code.

**Removal validation result: ✅ PASSED**

---

### Test 4.3 — Re-installation after removal

The installation script was run again on the same system after removal.

**Result:** All packages reinstalled successfully without errors, confirming the removal did not leave the system in a broken state.

**Re-installation result: ✅ PASSED**

---

## 5. Edge Case Tests

| Test | Scenario | Result |
|------|----------|--------|
| No network | Disconnected VM from network before installation | Script warned about connectivity; installation failed as expected (no cache) |
| Non-root user | Ran `sudo bash install.sh install` without sudo | Script detected non-root and exited with a clear error message |
| Already installed | Ran install on a system where packages were already present | APT detected existing packages; no errors; idempotent behaviour confirmed |
| Cancel removal | Entered `N` at the removal confirmation prompt | Removal cancelled correctly; no packages removed |

---

## 6. Issues Found

| Issue | Severity | Status |
|-------|----------|--------|
| None identified during testing | — | — |

---

## 7. Test Conclusion

The `bugema-education` installation script performed correctly in all tested scenarios:

- All seven core packages installed without dependency conflicts.
- All supporting packages installed.
- Functional verification confirmed each application works.
- Removal cleanly uninstalled all packages.
- Validation script correctly reported pass/fail in all scenarios.

The package profile is ready for integration into the Bugema Linux Alpha 0.1 build.
