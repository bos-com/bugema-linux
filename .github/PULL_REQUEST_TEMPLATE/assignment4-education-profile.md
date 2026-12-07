## Summary

This pull request implements the `bugema-education` software profile for Bugema Linux as part of Assignment 4 — Software Packaging and Educational Application Integration.

Closes #[issue-number]

---

## Changes

### New files

| File | Description |
|------|-------------|
| `packages/bugema-education/install.sh` | Prototype installation and removal script for the educational profile |
| `packages/bugema-education/control` | Debian package control file (prototype metadata) |
| `packages/bugema-education/dependencies.md` | Full dependency documentation for all profile packages |
| `packages/bugema-education/README.md` | Package directory documentation |
| `docs/packages/application-selection-report.md` | Five-application selection report with justifications |
| `docs/packages/installation-test-results.md` | Installation and removal test results from Ubuntu VM |
| `docs/packages/apt-repository-distribution.md` | Guide for distributing through a signed Bugema APT repository |

---

## Application Selection

Five applications were selected for the `bugema-education` profile:

| Application | Package | Justification |
|-------------|---------|---------------|
| Git | `git` | Version control for programming courses and open-source contribution |
| Python 3 | `python3`, `python3-pip`, `python3-venv` | Primary language for programming, data science, and research |
| OpenJDK 21 | `openjdk-21-jdk` | Java development for software engineering courses (LTS release) |
| LibreOffice | `libreoffice` | Office productivity for all university disciplines |
| Firefox | `firefox` | Web browsing, research, and web development |

Full justifications are in `docs/packages/application-selection-report.md`.

---

## APT and Debian Packaging

The `control` file in `packages/bugema-education/` demonstrates:
- `Package`, `Version`, `Architecture` metadata
- `Depends` field listing all required packages with version constraints
- `Recommends` and `Suggests` for optional enhancements
- `Description` field following Debian policy format

Dependency resolution, dpkg states, and verification commands are documented in `packages/bugema-education/dependencies.md`.

---

## Installation Script

`packages/bugema-education/install.sh` supports four actions:

```bash
sudo bash install.sh install    # Install all profile packages
sudo bash install.sh remove     # Remove all profile packages
bash install.sh validate        # Check all packages are installed
bash install.sh help            # Show usage
```

The script:
- checks for root privileges before install/remove;
- verifies APT availability;
- checks network connectivity;
- installs core and supporting packages separately;
- exits with a non-zero code if any core package fails;
- provides colour-coded output and a final summary.

---

## Testing

All tests were conducted in an Ubuntu 26.04 LTS VirtualBox virtual machine.

| Test | Result |
|------|--------|
| Package availability (apt-cache) | ✅ PASSED |
| Dry-run dependency resolution | ✅ PASSED |
| Full installation via script | ✅ PASSED |
| Validation after installation | ✅ PASSED |
| Functional verification (all 7 apps) | ✅ PASSED |
| Removal via script | ✅ PASSED |
| Validation after removal | ✅ PASSED |
| Re-installation after removal | ✅ PASSED |
| Non-root user error handling | ✅ PASSED |
| Already-installed idempotency | ✅ PASSED |

Full test details are in `docs/packages/installation-test-results.md`.

---

## Repository Distribution

`docs/packages/apt-repository-distribution.md` documents the full process for distributing this profile through a signed Bugema APT repository, including:
- Building the `.deb` package with `dpkg-deb`
- Creating the repository directory structure
- Generating and applying a GPG signing key
- Hosting with Nginx
- Configuring client systems
- Offline distribution via USB or `apt-offline`

---

## Checklist

- [ ] Code follows project conventions from `CONTRIBUTING.md`
- [ ] Script tested in Ubuntu 26.04 LTS virtual machine
- [ ] All five applications installed and functionally verified
- [ ] Removal tested and confirmed clean
- [ ] Documentation complete (selection report, dependencies, test results, distribution guide)
- [ ] No proprietary or non-FOSS packages included
- [ ] Pull request references the relevant issue
