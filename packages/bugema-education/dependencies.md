# Dependency Documentation

**Package:** `bugema-education`  
**Version:** 0.1.0  
**Profile:** Bugema Linux Educational Software Profile

---

## 1. Overview of APT and Debian Dependency Management

APT (Advanced Package Tool) manages software installation, removal, upgrades, and dependency resolution on Debian-based systems including Ubuntu.

### How APT resolves dependencies

When a package is installed, APT reads the `Depends:` field in the package's `control` file. It resolves the full dependency tree recursively, downloads all required packages from the configured repositories, and installs them in the correct order.

The main dependency fields in a `.deb` control file are:

| Field | Meaning |
|-------|---------|
| `Depends` | Packages that must be installed for this package to work. |
| `Pre-Depends` | Like `Depends`, but installed before this package (used for critical low-level packages). |
| `Recommends` | Packages not strictly required but strongly associated; installed by default. |
| `Suggests` | Optional packages that enhance functionality; not installed by default. |
| `Conflicts` | Packages that cannot be installed alongside this package. |
| `Breaks` | Packages whose functionality this package disrupts. |
| `Replaces` | Packages whose files this package supersedes. |

APT uses the `dpkg` database to track installed packages and their state.

### dpkg package states

| State code | Meaning |
|-----------|---------|
| `ii` | Correctly installed |
| `rc` | Removed but configuration files remain |
| `un` | Unknown (never installed or fully purged) |

---

## 2. Core Package Dependencies

### 2.1 git

| Dependency | Package | Version constraint | Notes |
|------------|---------|-------------------|-------|
| Required | `libcurl4` | `>= 7.16.3` | HTTPS transport |
| Required | `liberror-perl` | any | Error reporting |
| Required | `libexpat1` | `>= 2.0.1` | XML parsing |
| Required | `libpcre2-8-0` | `>= 10.22` | Regular expressions |
| Required | `zlib1g` | `>= 1:1.1.4` | Compression |
| Optional | `openssh-client` | any | SSH transport for remote repositories |
| Optional | `git-man` | any | Manual pages |

**Verification command:**
```bash
apt-cache depends git
```

---

### 2.2 python3

| Dependency | Package | Version constraint | Notes |
|------------|---------|-------------------|-------|
| Required | `libpython3-stdlib` | matching version | Standard library |
| Required | `python3-minimal` | matching version | Minimal interpreter |
| Required | `libexpat1` | `>= 2.1~beta3` | XML parsing |
| Required | `zlib1g` | `>= 1:1.2.0` | Compression |
| Required | `libssl3` | `>= 3.0.0` | SSL/TLS support |

**Verification command:**
```bash
apt-cache depends python3
```

---

### 2.3 python3-pip

| Dependency | Package | Version constraint | Notes |
|------------|---------|-------------------|-------|
| Required | `python3` | `>= 3.12` | Python 3 interpreter |
| Required | `python3-pkg-resources` | any | Package resource management |
| Required | `python3-setuptools` | any | Package installation tools |
| Required | `python3-wheel` | any | Built distribution format |

---

### 2.4 python3-venv

| Dependency | Package | Version constraint | Notes |
|------------|---------|-------------------|-------|
| Required | `python3` | matching version | Python 3 interpreter |
| Required | `python3-distutils` | matching version | Distribution utilities |

---

### 2.5 openjdk-21-jdk

| Dependency | Package | Version constraint | Notes |
|------------|---------|-------------------|-------|
| Required | `openjdk-21-jre` | `>= 21` | Java Runtime Environment |
| Required | `openjdk-21-jre-headless` | `>= 21` | Headless runtime |
| Required | `libc6` | `>= 2.17` | GNU C library |
| Required | `libgcc-s1` | `>= 3.0` | GCC runtime |
| Required | `libstdc++6` | `>= 10` | C++ standard library |
| Required | `ca-certificates-java` | any | Java certificate trust store |
| Required | `java-common` | `>= 0.56` | Java utilities and alternatives |

**Verification command:**
```bash
apt-cache depends openjdk-21-jdk
```

---

### 2.6 libreoffice

LibreOffice has a large dependency tree. Key dependencies are shown below.

| Dependency | Package | Purpose |
|------------|---------|---------|
| Required | `libreoffice-core` | Shared core components |
| Required | `libreoffice-writer` | Word processor |
| Required | `libreoffice-calc` | Spreadsheet |
| Required | `libreoffice-impress` | Presentations |
| Required | `libcairo2` | 2D graphics library |
| Required | `libgl1` | OpenGL support |
| Required | `libjpeg8` | JPEG image support |
| Required | `libpng16-16` | PNG image support |
| Required | `python3` | Macro scripting |
| Required | `fonts-opensymbol` | Symbol font set |
| Recommended | `libreoffice-help-en-us` | English help documentation |
| Suggested | `libreoffice-l10n-*` | Localisation packages |

**Verification command:**
```bash
apt-cache depends libreoffice
```

---

### 2.7 firefox

| Dependency | Package | Version constraint | Notes |
|------------|---------|-------------------|-------|
| Required | `libdbus-glib-1-2` | `>= 0.78` | D-Bus communication |
| Required | `libglib2.0-0` | `>= 2.42` | GLib utilities |
| Required | `libgtk-3-0` | `>= 3.14` | GTK+ 3 UI toolkit |
| Required | `libx11-6` | any | X11 display |
| Required | `libxrender1` | any | X Render extension |
| Required | `libxt6` | any | X toolkit intrinsics |
| Required | `libasound2` | `>= 1.0.16` | Audio (ALSA) |
| Required | `libcairo-gobject2` | any | Cairo GObject |
| Required | `ca-certificates` | any | SSL certificates |

**Verification command:**
```bash
apt-cache depends firefox
```

---

## 3. Supporting Package Dependencies

| Package | Key Dependencies |
|---------|----------------|
| `curl` | `libcurl4`, `libssl3`, `zlib1g` |
| `wget` | `libssl3`, `ca-certificates` |
| `vim` | `libpython3-stdlib`, `libacl1`, `libgpm2` |
| `gedit` | `libgtk-3-0`, `libglib2.0-0`, `python3-gi` |
| `build-essential` | `gcc`, `g++`, `make`, `dpkg-dev`, `libc6-dev` |
| `net-tools` | `libc6` |
| `htop` | `libncursesw6`, `libc6` |
| `tree` | `libc6` |

---

## 4. Checking Dependencies Before Installation

Before running the installation script, the following commands can verify package availability and dependency resolution without making changes:

```bash
# Check if a package exists in the repository
apt-cache show git
apt-cache show python3
apt-cache show openjdk-21-jdk
apt-cache show libreoffice
apt-cache show firefox

# Simulate what would be installed (dry run)
apt-get install --dry-run git python3 python3-pip python3-venv \
    openjdk-21-jdk libreoffice firefox curl wget vim gedit \
    build-essential net-tools htop tree

# Check reverse dependencies (what depends on a package)
apt-cache rdepends python3

# Search for a package
apt-cache search openjdk
```

---

## 5. Verifying Installed Packages

After installation, the following commands verify the installed state:

```bash
# List installed packages matching a pattern
dpkg -l | grep -E "(git|python3|openjdk|libreoffice|firefox)"

# Show full package information
dpkg -s git
dpkg -s python3
dpkg -s openjdk-21-jdk

# List files installed by a package
dpkg -L git

# Verify package integrity
dpkg --verify git
```

---

## 6. Dependency Conflict Avoidance

The packages in this profile are all sourced from the Ubuntu 26.04 LTS main repository. No third-party PPAs are used. This ensures:

- All packages are built against the same system libraries.
- No conflicting version constraints arise from mixing repositories.
- Security updates are applied uniformly through standard `apt-get upgrade`.

If a third-party repository is added in future (for example, a Bugema APT repository), the following practices should be followed:

- Pin the third-party repository to a lower priority than the Ubuntu main repository.
- Test for conflicts using `apt-get install --dry-run` before deployment.
- Document any intentional version pinning in `/etc/apt/preferences.d/`.

---

## 7. References

- Debian Policy Manual — Binary packages: https://www.debian.org/doc/debian-policy/ch-binary.html
- APT documentation: https://manpages.ubuntu.com/manpages/noble/man8/apt.8.html
- dpkg documentation: https://manpages.ubuntu.com/manpages/noble/man1/dpkg.1.html
- Ubuntu package search: https://packages.ubuntu.com
