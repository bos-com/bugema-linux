# APT Repository Distribution Guide

**Package:** `bugema-education`  
**Topic:** Distributing the Bugema Education Profile through a Signed APT Repository  
**Author:** Bugema Open Source Community (BOSC)  
**Date:** 2026-12-06

---

## 1. Introduction

This document describes how the `bugema-education` package could eventually be distributed to Bugema University computers through a signed, institutionally managed APT repository.

A signed APT repository provides:

- secure, authenticated package distribution;
- automated installation and updates using standard `apt-get` commands;
- centralised control over which versions of packages are deployed;
- offline distribution through local mirrors; and
- integration with existing Ubuntu package management workflows.

This guide follows the approach established in [ADR-003](../architecture/adr/ADR-003-apt-deb-package-management.md).

---

## 2. What is a Signed APT Repository?

An APT repository is a structured directory of `.deb` package files, metadata, and index files hosted on a web server, local server, or removable media.

A **signed** repository uses GPG (GNU Privacy Guard) cryptographic signatures to guarantee:

- the packages were published by the repository owner (authenticity);
- the packages have not been modified in transit (integrity); and
- clients can verify the repository before trusting any packages.

APT verifies the GPG signature automatically before installing any package from a configured repository.

---

## 3. Building the Bugema Package

Before the repository can be created, the `bugema-education` package must be built as a `.deb` file.

### 3.1 Directory structure

The standard Debian package source layout is:

```text
bugema-education_0.1.0/
├── DEBIAN/
│   ├── control          ← Package metadata (see packages/bugema-education/control)
│   ├── postinst         ← Post-installation script (optional)
│   └── prerm            ← Pre-removal script (optional)
└── usr/
    └── share/
        ├── bugema-education/
        │   └── install.sh
        └── doc/
            └── bugema-education/
                └── copyright
```

### 3.2 Building the .deb file

```bash
# Create the package directory structure
mkdir -p bugema-education_0.1.0/DEBIAN
mkdir -p bugema-education_0.1.0/usr/share/bugema-education
mkdir -p bugema-education_0.1.0/usr/share/doc/bugema-education

# Copy files
cp packages/bugema-education/control bugema-education_0.1.0/DEBIAN/
cp packages/bugema-education/install.sh bugema-education_0.1.0/usr/share/bugema-education/

# Set correct permissions
chmod 755 bugema-education_0.1.0/DEBIAN
chmod 644 bugema-education_0.1.0/DEBIAN/control
chmod 755 bugema-education_0.1.0/usr/share/bugema-education/install.sh

# Build the .deb package
dpkg-deb --build bugema-education_0.1.0

# Output: bugema-education_0.1.0.deb
```

### 3.3 Linting the package

The `lintian` tool checks `.deb` packages for policy compliance:

```bash
sudo apt-get install lintian
lintian bugema-education_0.1.0.deb
```

---

## 4. Creating the APT Repository

### 4.1 Install repository tools

```bash
sudo apt-get install dpkg-dev gnupg apt-utils
```

### 4.2 Create the repository directory structure

```bash
mkdir -p /srv/bugema-repo/pool/main/b/bugema-education
mkdir -p /srv/bugema-repo/dists/noble/main/binary-amd64
```

> **Note:** `noble` is the Ubuntu 24.04 codename. Use `plucky` for Ubuntu 25.04 or the appropriate codename for Ubuntu 26.04 LTS once confirmed.

### 4.3 Copy the package

```bash
cp bugema-education_0.1.0.deb \
   /srv/bugema-repo/pool/main/b/bugema-education/
```

### 4.4 Generate package index

```bash
cd /srv/bugema-repo

dpkg-scanpackages pool/main /dev/null \
  | gzip -9c > dists/noble/main/binary-amd64/Packages.gz

dpkg-scanpackages pool/main /dev/null \
  > dists/noble/main/binary-amd64/Packages
```

### 4.5 Generate the Release file

```bash
cat > /srv/bugema-repo/dists/noble/Release << EOF
Origin: Bugema Linux
Label: Bugema Linux
Suite: noble
Codename: noble
Version: 0.1
Architectures: amd64
Components: main
Description: Bugema University APT Repository
Date: $(date -Ru)
EOF

# Append SHA256 checksums
cd /srv/bugema-repo/dists/noble
apt-ftparchive release . >> Release
```

---

## 5. Generating and Applying the GPG Signing Key

### 5.1 Generate the Bugema repository signing key

```bash
gpg --batch --gen-key << EOF
Key-Type: RSA
Key-Length: 4096
Subkey-Type: RSA
Subkey-Length: 4096
Name-Real: Bugema Linux
Name-Email: bosc@bugema.ac.ug
Expire-Date: 2y
%no-protection
%commit
EOF
```

### 5.2 Export the public key

```bash
gpg --armor --export bosc@bugema.ac.ug \
  > /srv/bugema-repo/bugema-linux-keyring.gpg
```

This public key file will be distributed to all Bugema Linux installations.

### 5.3 Sign the Release file

```bash
cd /srv/bugema-repo/dists/noble
gpg --default-key bosc@bugema.ac.ug \
    --armor --detach-sign \
    --output InRelease Release

gpg --default-key bosc@bugema.ac.ug \
    --clearsign \
    --output InRelease Release
```

The signed `InRelease` file is what APT verifies when connecting to the repository.

---

## 6. Hosting the Repository

### 6.1 Hosting options

| Option | Suitable for | Notes |
|--------|-------------|-------|
| Apache or Nginx on campus server | LAN / institutional deployment | Recommended for Bugema University campus use |
| GitHub Pages | Development and testing | Free; suitable for prototype distribution |
| Local USB / ISO | Fully offline environments | Packages bundled on removable media |
| Local APT mirror | Offline lab deployments | Full Ubuntu + Bugema packages mirrored |

### 6.2 Nginx configuration example

```nginx
server {
    listen 80;
    server_name repo.bugema.ac.ug;

    root /srv/bugema-repo;
    autoindex on;

    location / {
        try_files $uri $uri/ =404;
    }
}
```

---

## 7. Configuring Client Systems

### 7.1 Add the Bugema repository signing key

```bash
sudo install -m 644 \
  /path/to/bugema-linux-keyring.gpg \
  /etc/apt/trusted.gpg.d/bugema-linux.gpg
```

### 7.2 Add the repository source

```bash
echo "deb [signed-by=/etc/apt/trusted.gpg.d/bugema-linux.gpg] \
  http://repo.bugema.ac.ug noble main" \
  | sudo tee /etc/apt/sources.list.d/bugema-linux.list
```

### 7.3 Install the package

```bash
sudo apt-get update
sudo apt-get install bugema-education
```

After this, the `bugema-education` package installs exactly like any other Ubuntu package, automatically pulling in its declared dependencies.

---

## 8. Keeping the Repository Updated

When a new version of the package is released:

1. Build the new `.deb` with the updated version in the `control` file.
2. Copy it to `pool/main/b/bugema-education/`.
3. Regenerate `Packages`, `Packages.gz`, and `Release`.
4. Re-sign the `Release` file.
5. Clients run `sudo apt-get update && sudo apt-get upgrade` to receive the new version.

---

## 9. Offline Distribution

For university laboratories without reliable Internet access, the repository can be distributed offline using:

**USB / LAN method:**
```bash
# Create a local repository on USB drive
mkdir -p /media/usb/bugema-repo
rsync -av /srv/bugema-repo/ /media/usb/bugema-repo/

# On offline client, add local source
echo "deb [trusted=yes] file:///media/usb/bugema-repo noble main" \
  | sudo tee /etc/apt/sources.list.d/bugema-local.list

sudo apt-get update
sudo apt-get install bugema-education
```

**apt-offline method:**
```bash
# On offline machine, generate a request file
sudo apt-offline set /tmp/apt-offline.sig --install-packages bugema-education

# On online machine, download the packages
apt-offline get /tmp/apt-offline.sig --bundle /tmp/bugema-bundle.zip

# Transfer bundle.zip to offline machine and install
sudo apt-offline install /tmp/bugema-bundle.zip
```

---

## 10. Security Considerations

| Consideration | Recommendation |
|---------------|---------------|
| Key storage | Store the private GPG key on an offline, secured system; never commit it to version control |
| Key rotation | Rotate the signing key every two years; publish the new public key in advance |
| Package integrity | Use SHA-256 checksums in the Release file; verify before publishing |
| HTTPS | Serve the repository over HTTPS in production; use a university-issued TLS certificate |
| Access control | Restrict write access to the repository directory to the release manager role |
| Dependency auditing | Review all third-party dependencies before adding them to the Bugema repository |

---

## 11. Summary

Distributing the `bugema-education` profile through a signed APT repository gives Bugema University a professional, maintainable, and secure software delivery mechanism. It follows established Debian and Ubuntu packaging conventions, integrates with the standard `apt-get` workflow that students and administrators already use, and supports both online and offline deployment scenarios.

The steps are:

1. Build the `.deb` package from the control file and scripts in this repository.
2. Create a repository directory structure on a campus or cloud server.
3. Generate a GPG signing key and sign the Release file.
4. Host the repository with Nginx or Apache.
5. Configure client systems with the public key and source entry.
6. Install and update with standard `apt-get` commands.

---

## 12. References

- Debian Repository HOWTO: https://wiki.debian.org/HowToSetupADebianRepository
- APT Secure: https://wiki.debian.org/SecureApt
- dpkg-deb manual: https://manpages.ubuntu.com/manpages/man1/dpkg-deb.1.html
- GPG key management: https://gnupg.org/documentation/
- ADR-003 APT Packaging: `docs/architecture/adr/ADR-003-apt-deb-package-management.md`
