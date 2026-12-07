# Application Selection Report

**Package:** `bugema-education`  
**Profile:** Bugema Linux Educational Software Profile  
**Version:** 0.1.0  
**Author:** Bugema Open Source Community (BOSC)  
**Institution:** Bugema University, Uganda  
**Date:** 2026-12-06  
**Assignment:** Assignment 4 — Software Packaging and Educational Application Integration

---

## 1. Introduction

This report documents the selection and justification of five core applications included in the `bugema-education` software profile for Bugema Linux.

The selection criteria applied were:

- **Educational relevance:** direct support for university teaching and learning.
- **Disciplinary coverage:** programming, productivity, and research.
- **Licence:** free and open-source software (FOSS) with a licence compatible with Bugema Linux.
- **Package availability:** present in the Ubuntu 26.04 LTS APT repository.
- **Resource profile:** usable on modest hardware in low-connectivity environments.
- **Community support:** active upstream maintenance and documentation.
- **Offline suitability:** functional without a continuous Internet connection once installed.

---

## 2. Selected Applications

### 2.1 Git

| Attribute | Detail |
|-----------|--------|
| **Package name** | `git` |
| **APT repository** | Ubuntu 26.04 LTS (main) |
| **Licence** | GNU GPL v2 |
| **Category** | Programming / Version control |

#### Justification

Git is the industry-standard distributed version control system. At Bugema University, students in computing and software engineering courses are required to manage and share source code, track changes, and collaborate on group assignments. Git is the primary tool used to interact with the Bugema Linux project repository on GitHub.

Teaching Git directly addresses the following course outcomes:

- Understanding distributed version control concepts.
- Branching, merging, and resolving conflicts.
- Collaborating on open-source projects through pull requests.
- Writing meaningful commit messages and maintaining a project history.

Git is a command-line application with minimal dependencies and very low resource requirements. It operates entirely offline once installed, which is important in environments with limited connectivity.

---

### 2.2 Python 3

| Attribute | Detail |
|-----------|--------|
| **Package names** | `python3`, `python3-pip`, `python3-venv` |
| **APT repository** | Ubuntu 26.04 LTS (main) |
| **Licence** | Python Software Foundation Licence (PSFL) — FOSS compatible |
| **Category** | Programming / Scripting / Data science |

#### Justification

Python 3 is one of the most widely used programming languages in education, data science, artificial intelligence, and scientific research. It is the primary language taught in introductory programming courses at many universities, including programming courses at Bugema University.

Including `python3-pip` enables students to install additional Python packages for data analysis (pandas, numpy, matplotlib), machine learning (scikit-learn), and web development (Flask, Django). Including `python3-venv` enables isolated project environments, which reflects professional development practice.

Python is consistent with the Bugema Linux roadmap objective of supporting artificial intelligence, machine learning, and research computing.

---

### 2.3 OpenJDK 21

| Attribute | Detail |
|-----------|--------|
| **Package name** | `openjdk-21-jdk` |
| **APT repository** | Ubuntu 26.04 LTS (main) |
| **Licence** | GNU GPL v2 with Classpath Exception |
| **Category** | Programming / Software engineering |

#### Justification

Java is a core language in software engineering education. OpenJDK is the free and open-source implementation of the Java Platform, Standard Edition. OpenJDK 21 is a Long-Term Support (LTS) release, which aligns with Bugema Linux's emphasis on long-term stability.

Java courses at Bugema University and many partner institutions require a JDK for compiling and running Java applications. OpenJDK also supports Android development toolchains and enterprise application development, which are relevant career pathways for Bugema graduates.

Using the `-jdk` variant (rather than `-jre`) installs both the runtime and the compiler, enabling students to compile, run, and debug Java programs.

---

### 2.4 LibreOffice

| Attribute | Detail |
|-----------|--------|
| **Package name** | `libreoffice` |
| **APT repository** | Ubuntu 26.04 LTS (main) |
| **Licence** | Mozilla Public Licence v2 |
| **Category** | Productivity / Office suite |

#### Justification

LibreOffice is a complete, free, and open-source office productivity suite that includes a word processor (Writer), spreadsheet application (Calc), presentation tool (Impress), and database front-end (Base). It is compatible with Microsoft Office file formats, which is important for students who exchange documents with institutions and employers using proprietary software.

At Bugema University, students across all disciplines require an office suite for:

- writing reports and assignments;
- creating presentations for courses and seminars;
- managing data in spreadsheets for research; and
- producing formatted academic documents.

LibreOffice operates entirely offline and is well-suited to low-connectivity environments. It is supported on all hardware profiles targeted by Bugema Linux.

---

### 2.5 Firefox

| Attribute | Detail |
|-----------|--------|
| **Package name** | `firefox` |
| **APT repository** | Ubuntu 26.04 LTS (main) |
| **Licence** | Mozilla Public Licence v2 |
| **Category** | Productivity / Research / Internet |

#### Justification

A web browser is essential for academic research, accessing online learning resources, using the university portal, downloading course materials, and participating in online assignments and examinations.

Firefox is a free and open-source browser with strong privacy controls, developer tools, and cross-platform support. Its developer console and inspector tools make it valuable for web development courses. It supports offline reading through cached pages and is actively maintained by Mozilla with regular security updates.

Firefox is preferred over proprietary browsers because it aligns with the open-source values of the Bugema Linux project, does not require vendor accounts, and is fully available in the Ubuntu APT repository.

---

## 3. Summary Table

| Application | Package(s) | Licence | Category | Priority |
|-------------|-----------|---------|----------|----------|
| Git | `git` | GPL v2 | Programming | Essential |
| Python 3 | `python3` `python3-pip` `python3-venv` | PSFL | Programming / Research | Essential |
| OpenJDK 21 | `openjdk-21-jdk` | GPL v2 | Programming | Essential |
| LibreOffice | `libreoffice` | MPL v2 | Productivity | Essential |
| Firefox | `firefox` | MPL v2 | Research / Internet | Essential |

---

## 4. Additional Recommended Packages

The following packages are included in the `bugema-education` profile as supporting tools.

| Package | Purpose |
|---------|---------|
| `curl` | Command-line data transfer; used in scripts and tutorials |
| `wget` | File downloading; useful in offline environments |
| `vim` | Lightweight terminal text editor |
| `gedit` | Graphical text editor for less experienced users |
| `build-essential` | C/C++ compiler toolchain (gcc, make); required for compiling packages |
| `net-tools` | Basic network diagnostics (ifconfig, netstat) |
| `htop` | Interactive process viewer; useful for system administration teaching |
| `tree` | Directory tree display; useful for file system tutorials |

---

## 5. Alignment with Bugema Linux Roadmap

The Alpha 0.1 roadmap documented in the project README explicitly targets the following:

> Web browser, Git, Python, Java, LibreOffice

This report confirms that all five roadmap targets are covered by the `bugema-education` profile.

---

## 6. References

- Bugema Linux README: `README.md`
- System Architecture: `docs/architecture/system-architecture.md`
- ADR-003 APT Packaging: `docs/architecture/adr/ADR-003-apt-deb-package-management.md`
- Ubuntu 26.04 LTS package repository: https://packages.ubuntu.com
