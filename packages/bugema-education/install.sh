#!/bin/bash
# =============================================================================
# Bugema Linux - Educational Software Profile Installation Script
# Package: bugema-education
# Version: 0.1.0
# Maintainer: Bugema Open Source Community (BOSC) <bosc@bugema.ac.ug>
# Institution: Bugema University, Uganda
# Licence: MIT
# =============================================================================
#
# DESCRIPTION
#   Installs the Bugema Linux educational software profile.
#   This script installs and validates a curated set of open-source
#   applications for university teaching, learning, programming,
#   productivity, and research.
#
# USAGE
#   Install:    sudo bash install.sh install
#   Remove:     sudo bash install.sh remove
#   Validate:   bash install.sh validate
#   Help:       bash install.sh help
#
# REQUIREMENTS
#   - Ubuntu 26.04 LTS (or compatible Debian-based system)
#   - Internet connection for initial installation
#   - sudo / root privileges for install and remove actions
#
# =============================================================================

set -euo pipefail

# -----------------------------------------------------------------------------
# Configuration
# -----------------------------------------------------------------------------

PROFILE_NAME="bugema-education"
PROFILE_VERSION="0.1.0"
LOG_FILE="/var/log/bugema-education-install.log"
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

# -----------------------------------------------------------------------------
# Core educational packages
# Each entry: "package_name:description"
# -----------------------------------------------------------------------------

CORE_PACKAGES=(
    "git:Distributed version control system"
    "python3:Python 3 programming language interpreter"
    "python3-pip:Python 3 package installer"
    "python3-venv:Python 3 virtual environment support"
    "openjdk-21-jdk:OpenJDK 21 Java Development Kit (LTS)"
    "libreoffice:LibreOffice office productivity suite"
    "firefox:Mozilla Firefox web browser"
)

# -----------------------------------------------------------------------------
# Supporting packages
# -----------------------------------------------------------------------------

SUPPORT_PACKAGES=(
    "curl:Command-line data transfer tool"
    "wget:Network file downloader"
    "vim:Vi IMproved terminal text editor"
    "gedit:GNOME graphical text editor"
    "build-essential:C/C++ compiler toolchain (gcc, make, g++)"
    "net-tools:Network diagnostics tools (ifconfig, netstat)"
    "htop:Interactive process viewer"
    "tree:Directory tree display utility"
)

# -----------------------------------------------------------------------------
# Colour output helpers
# -----------------------------------------------------------------------------

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
BOLD='\033[1m'
NC='\033[0m' # No colour

log()     { echo -e "${BLUE}[INFO]${NC}  $*"; }
success() { echo -e "${GREEN}[OK]${NC}    $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC}  $*"; }
error()   { echo -e "${RED}[ERROR]${NC} $*" >&2; }
header()  { echo -e "\n${BOLD}=== $* ===${NC}"; }

# -----------------------------------------------------------------------------
# Logging
# -----------------------------------------------------------------------------

init_log() {
    if [ "$(id -u)" -eq 0 ]; then
        echo "[$TIMESTAMP] $PROFILE_NAME $PROFILE_VERSION - Action: ${1:-unknown}" >> "$LOG_FILE" 2>/dev/null || true
    fi
}

# -----------------------------------------------------------------------------
# Prerequisite checks
# -----------------------------------------------------------------------------

check_root() {
    if [ "$(id -u)" -ne 0 ]; then
        error "This action requires root privileges. Run: sudo bash install.sh $1"
        exit 1
    fi
}

check_apt() {
    if ! command -v apt-get &>/dev/null; then
        error "APT package manager not found. This script requires a Debian-based system."
        exit 1
    fi
}

check_connectivity() {
    log "Checking network connectivity..."
    if ping -c 1 -W 3 archive.ubuntu.com &>/dev/null 2>&1; then
        success "Network connectivity confirmed."
    else
        warn "Cannot reach archive.ubuntu.com. Installation may fail if packages are not cached."
        warn "Continuing — packages may be available from a local cache or mirror."
    fi
}

# -----------------------------------------------------------------------------
# Package name extraction helper
# -----------------------------------------------------------------------------

pkg_name() {
    echo "${1%%:*}"
}

pkg_desc() {
    echo "${1#*:}"
}

# -----------------------------------------------------------------------------
# Install action
# -----------------------------------------------------------------------------

do_install() {
    check_root "install"
    check_apt
    check_connectivity
    init_log "install"

    header "Bugema Linux Educational Profile — Installation"
    log "Profile:  $PROFILE_NAME $PROFILE_VERSION"
    log "Date:     $TIMESTAMP"
    echo ""

    # Update package index
    header "Updating APT package index"
    log "Running: apt-get update"
    apt-get update -qq
    success "Package index updated."

    # Install core packages
    header "Installing Core Educational Packages"
    local failed_core=()
    for entry in "${CORE_PACKAGES[@]}"; do
        local pkg
        pkg=$(pkg_name "$entry")
        local desc
        desc=$(pkg_desc "$entry")
        log "Installing: $pkg — $desc"
        if apt-get install -y --no-install-recommends "$pkg" -qq; then
            success "Installed: $pkg"
        else
            error "Failed to install: $pkg"
            failed_core+=("$pkg")
        fi
    done

    # Install supporting packages
    header "Installing Supporting Packages"
    local failed_support=()
    for entry in "${SUPPORT_PACKAGES[@]}"; do
        local pkg
        pkg=$(pkg_name "$entry")
        local desc
        desc=$(pkg_desc "$entry")
        log "Installing: $pkg — $desc"
        if apt-get install -y --no-install-recommends "$pkg" -qq; then
            success "Installed: $pkg"
        else
            warn "Could not install supporting package: $pkg (non-critical)"
            failed_support+=("$pkg")
        fi
    done

    # Summary
    header "Installation Summary"
    echo ""
    echo "  Profile:          $PROFILE_NAME $PROFILE_VERSION"
    echo "  Core packages:    ${#CORE_PACKAGES[@]} targeted"
    echo "  Support packages: ${#SUPPORT_PACKAGES[@]} targeted"
    echo ""

    if [ ${#failed_core[@]} -gt 0 ]; then
        error "The following core packages failed to install:"
        for p in "${failed_core[@]}"; do
            error "  - $p"
        done
        echo ""
        error "Installation completed with errors. Check the log: $LOG_FILE"
        exit 1
    else
        success "All core packages installed successfully."
    fi

    if [ ${#failed_support[@]} -gt 0 ]; then
        warn "The following supporting packages could not be installed:"
        for p in "${failed_support[@]}"; do
            warn "  - $p"
        done
    fi

    echo ""
    success "bugema-education profile installation complete."
    log "Log file: $LOG_FILE"
}

# -----------------------------------------------------------------------------
# Remove action
# -----------------------------------------------------------------------------

do_remove() {
    check_root "remove"
    check_apt
    init_log "remove"

    header "Bugema Linux Educational Profile — Removal"
    log "Profile:  $PROFILE_NAME $PROFILE_VERSION"
    log "Date:     $TIMESTAMP"
    echo ""

    warn "This will remove the bugema-education profile packages."
    warn "Packages that were already installed before this profile was applied"
    warn "will also be removed. User data and configuration files are preserved."
    echo ""
    read -r -p "Continue with removal? [y/N] " confirm
    if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
        log "Removal cancelled by user."
        exit 0
    fi

    # Collect all package names
    all_packages=()
    for entry in "${CORE_PACKAGES[@]}" "${SUPPORT_PACKAGES[@]}"; do
        all_packages+=("$(pkg_name "$entry")")
    done

    header "Removing packages"
    for pkg in "${all_packages[@]}"; do
        if dpkg -l "$pkg" &>/dev/null 2>&1; then
            log "Removing: $pkg"
            apt-get remove -y "$pkg" -qq && success "Removed: $pkg" || warn "Could not remove: $pkg"
        else
            log "Not installed, skipping: $pkg"
        fi
    done

    # Clean up unused dependencies
    header "Cleaning up unused dependencies"
    apt-get autoremove -y -qq
    success "Autoremove complete."

    echo ""
    success "bugema-education profile removal complete."
}

# -----------------------------------------------------------------------------
# Validate action
# -----------------------------------------------------------------------------

do_validate() {
    header "Bugema Linux Educational Profile — Validation"
    log "Profile:  $PROFILE_NAME $PROFILE_VERSION"
    log "Date:     $TIMESTAMP"
    echo ""

    local pass=0
    local fail=0
    local warn_count=0

    # Check each core package
    header "Core Package Validation"
    printf "  %-30s %-12s %-40s\n" "Package" "Status" "Version / Notes"
    printf "  %-30s %-12s %-40s\n" "-------" "------" "---------------"

    for entry in "${CORE_PACKAGES[@]}"; do
        local pkg
        pkg=$(pkg_name "$entry")
        if dpkg -l "$pkg" 2>/dev/null | grep -q "^ii"; then
            local version
            version=$(dpkg -l "$pkg" 2>/dev/null | grep "^ii" | awk '{print $3}')
            printf "  %-30s ${GREEN}%-12s${NC} %-40s\n" "$pkg" "INSTALLED" "$version"
            ((pass++))
        else
            printf "  %-30s ${RED}%-12s${NC} %-40s\n" "$pkg" "MISSING" "Not installed"
            ((fail++))
        fi
    done

    # Check supporting packages
    echo ""
    header "Supporting Package Validation"
    printf "  %-30s %-12s %-40s\n" "Package" "Status" "Version / Notes"
    printf "  %-30s %-12s %-40s\n" "-------" "------" "---------------"

    for entry in "${SUPPORT_PACKAGES[@]}"; do
        local pkg
        pkg=$(pkg_name "$entry")
        if dpkg -l "$pkg" 2>/dev/null | grep -q "^ii"; then
            local version
            version=$(dpkg -l "$pkg" 2>/dev/null | grep "^ii" | awk '{print $3}')
            printf "  %-30s ${GREEN}%-12s${NC} %-40s\n" "$pkg" "INSTALLED" "$version"
        else
            printf "  %-30s ${YELLOW}%-12s${NC} %-40s\n" "$pkg" "OPTIONAL" "Not installed"
            ((warn_count++))
        fi
    done

    # Command availability check
    echo ""
    header "Command Availability Check"
    declare -A CMD_MAP=(
        ["git"]="git --version"
        ["python3"]="python3 --version"
        ["pip3"]="pip3 --version"
        ["java"]="java -version"
        ["javac"]="javac -version"
        ["firefox"]="firefox --version"
        ["curl"]="curl --version"
        ["wget"]="wget --version"
        ["vim"]="vim --version"
    )

    for cmd in "${!CMD_MAP[@]}"; do
        if command -v "$cmd" &>/dev/null; then
            local ver
            ver=$(${CMD_MAP[$cmd]} 2>&1 | head -1)
            printf "  %-15s ${GREEN}%-10s${NC} %s\n" "$cmd" "FOUND" "$ver"
        else
            printf "  %-15s ${YELLOW}%-10s${NC} %s\n" "$cmd" "NOT FOUND" ""
        fi
    done

    # Summary
    echo ""
    header "Validation Summary"
    echo ""
    echo "  Core packages installed:   $pass / ${#CORE_PACKAGES[@]}"
    echo "  Core packages missing:     $fail"
    echo "  Optional packages absent:  $warn_count"
    echo ""

    if [ "$fail" -eq 0 ]; then
        success "All core packages are installed. Profile validation PASSED."
        exit 0
    else
        error "$fail core package(s) are missing. Profile validation FAILED."
        error "Run: sudo bash install.sh install"
        exit 1
    fi
}

# -----------------------------------------------------------------------------
# Help
# -----------------------------------------------------------------------------

do_help() {
    echo ""
    echo "  Bugema Linux Educational Profile — Installation Script"
    echo "  Version: $PROFILE_VERSION"
    echo ""
    echo "  USAGE"
    echo "    sudo bash install.sh install    Install the bugema-education profile"
    echo "    sudo bash install.sh remove     Remove the bugema-education profile"
    echo "    bash install.sh validate        Validate that all packages are installed"
    echo "    bash install.sh help            Show this help message"
    echo ""
    echo "  CORE PACKAGES"
    for entry in "${CORE_PACKAGES[@]}"; do
        printf "    %-30s %s\n" "$(pkg_name "$entry")" "$(pkg_desc "$entry")"
    done
    echo ""
    echo "  SUPPORTING PACKAGES"
    for entry in "${SUPPORT_PACKAGES[@]}"; do
        printf "    %-30s %s\n" "$(pkg_name "$entry")" "$(pkg_desc "$entry")"
    done
    echo ""
    echo "  MAINTAINER"
    echo "    Bugema Open Source Community (BOSC)"
    echo "    Bugema University, Uganda"
    echo "    https://github.com/bos-com/bugema-linux"
    echo ""
}

# -----------------------------------------------------------------------------
# Entry point
# -----------------------------------------------------------------------------

ACTION="${1:-help}"

case "$ACTION" in
    install)   do_install ;;
    remove)    do_remove ;;
    validate)  do_validate ;;
    help|--help|-h) do_help ;;
    *)
        error "Unknown action: $ACTION"
        do_help
        exit 1
        ;;
esac
