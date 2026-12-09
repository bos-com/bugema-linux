#!/usr/bin/env bash
# Bugema Linux Workstation Security Configuration and Audit Script
# Configures UFW firewall rules and automatic security updates, inspects
# users/privileges, AppArmor status/profiles, and system logs, and captures
# sanitized, verbatim evidence logs under docs/security/evidence/.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
EVIDENCE_DIR="${REPO_ROOT}/docs/security/evidence"
APPLY_CHANGES=1

usage() {
  cat <<'EOF'
Usage: sudo ./configure-and-audit-workstation.sh [options]

Options:
  --evidence-dir <dir>   Output directory for verbatim evidence logs
                         (default: <repo>/docs/security/evidence)
  --audit-only           Do not install packages or modify UFW/APT config;
                         capture read-only evidence only
  -h, --help             Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --evidence-dir)
      EVIDENCE_DIR="${2:?Missing value for --evidence-dir}"
      shift 2
      ;;
    --audit-only)
      APPLY_CHANGES=0
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ "${EUID}" -ne 0 ]]; then
  echo "Error: run this script as root or with sudo." >&2
  exit 1
fi

mkdir -p "${EVIDENCE_DIR}"

run_section() {
  local outfile="$1"
  local title="$2"
  shift 2
  {
    echo "========================================================================"
    echo "SECTION: ${title}"
    echo "TIMESTAMP: $(date -Is)"
    echo "========================================================================"
  } > "${outfile}"
}

append_cmd() {
  local outfile="$1"
  local label="$2"
  shift 2
  {
    echo ""
    echo "--- [${label}] ---"
    echo "\$ $*"
    "$@" 2>&1 || echo "[exit code: $?]"
  } >> "${outfile}"
}

# 1. System Identification
OUT_ID="${EVIDENCE_DIR}/01-system-identity.txt"
run_section "${OUT_ID}" "Workstation Identity & Architecture Baseline"
append_cmd "${OUT_ID}" "OS Release" cat /etc/os-release
append_cmd "${OUT_ID}" "Kernel & Architecture" uname -a
append_cmd "${OUT_ID}" "Hostnamectl" hostnamectl
append_cmd "${OUT_ID}" "Kernel Command Line" cat /proc/cmdline
append_cmd "${OUT_ID}" "Virtualization Detect" systemd-detect-virt

# 2. Install required security tooling (when applying changes)
if [[ "${APPLY_CHANGES}" -eq 1 ]]; then
  export DEBIAN_FRONTEND=noninteractive
  apt-get update -qq
  apt-get install -y -qq ufw unattended-upgrades apt-listchanges apparmor apparmor-utils
fi

# 3. UFW Firewall Configuration & Verification
OUT_UFW="${EVIDENCE_DIR}/02-ufw-firewall.txt"
run_section "${OUT_UFW}" "UFW Firewall Configuration and Status"
if [[ "${APPLY_CHANGES}" -eq 1 ]] && command -v ufw >/dev/null 2>&1; then
  {
    echo ""
    echo "--- [Configure UFW Baseline Policy] ---"
    ufw default deny incoming 2>&1 || true
    ufw default allow outgoing 2>&1 || true
    ufw limit 22/tcp comment "Rate-limited SSH access" 2>&1 || true
    ufw logging on 2>&1 || true
    ufw --force enable 2>&1 || echo "[exit code: $?]"
    systemctl enable --now ufw 2>&1 || true
  } >> "${OUT_UFW}"
fi
append_cmd "${OUT_UFW}" "UFW Binary" command -v ufw
append_cmd "${OUT_UFW}" "UFW Added Rules" ufw show added
append_cmd "${OUT_UFW}" "UFW Status Verbose" ufw status verbose
append_cmd "${OUT_UFW}" "UFW Numbered Rules" ufw status numbered
append_cmd "${OUT_UFW}" "UFW Service Status" systemctl status ufw --no-pager
append_cmd "${OUT_UFW}" "nftables Ruleset Summary" nft list tables

# 4. User Accounts & Administrative Privileges (no password hashes exposed)
OUT_USERS="${EVIDENCE_DIR}/03-users-and-privileges.txt"
run_section "${OUT_USERS}" "User Accounts, Groups, and Sudo Privileges"
append_cmd "${OUT_USERS}" "UID 0 and Interactive Accounts" bash -c "awk -F: '\$3==0 || \$3>=1000 || \$7 !~ /(nologin|false|sync)/ {print \$1\":\"\$3\":\"\$4\":\"\$6\":\"\$7}' /etc/passwd"
append_cmd "${OUT_USERS}" "Password Lock/Status Summary (passwd -Sa)" passwd -Sa
append_cmd "${OUT_USERS}" "Privileged Groups" getent group root sudo adm wheel shadow docker
append_cmd "${OUT_USERS}" "Sudoers Policy (non-comment lines)" bash -c "grep -vE '^(#|\s*$)' /etc/sudoers"
append_cmd "${OUT_USERS}" "Sudoers Drop-in Directory" ls -la /etc/sudoers.d
append_cmd "${OUT_USERS}" "Critical Auth File Permissions" ls -l /etc/passwd /etc/group /etc/shadow /etc/gshadow /etc/sudoers
append_cmd "${OUT_USERS}" "Login.defs Password Policy" bash -c "grep -E '^(PASS_MAX_DAYS|PASS_MIN_DAYS|PASS_WARN_AGE|UMASK|ENCRYPT_METHOD)' /etc/login.defs"
append_cmd "${OUT_USERS}" "Recent Logins" bash -c "if command -v last >/dev/null 2>&1; then last -n 10; elif command -v wtmpdb >/dev/null 2>&1; then wtmpdb last -n 10; else journalctl _COMM=login -n 10 --no-pager; fi"

# 5. Automatic Security Updates Configuration
OUT_UPDATES="${EVIDENCE_DIR}/04-automatic-updates.txt"
run_section "${OUT_UPDATES}" "Automatic Security Updates (unattended-upgrades)"
if [[ "${APPLY_CHANGES}" -eq 1 ]]; then
  cat <<'EOF' > /etc/apt/apt.conf.d/20auto-upgrades
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Download-Upgradeable-Packages "1";
APT::Periodic::AutocleanInterval "7";
APT::Periodic::Unattended-Upgrade "1";
EOF

  cat <<'EOF' > /etc/apt/apt.conf.d/51bugema-security-updates
// Bugema Linux Workstation Automatic Security Update Overrides
// Supports Ubuntu LTS security pocket and Debian/Kali security/rolling origins.
Unattended-Upgrade::Origins-Pattern {
        "origin=Ubuntu,archive=${distro_codename}-security,label=Ubuntu";
        "origin=Debian,codename=${distro_codename}-security,label=Debian-Security";
        "origin=Kali,archive=kali-last-snapshot";
        "origin=Kali,archive=kali-rolling";
};
Unattended-Upgrade::Package-Blacklist {
};
Unattended-Upgrade::AutoFixInterruptedDpkg "true";
Unattended-Upgrade::MinimalSteps "true";
Unattended-Upgrade::Remove-Unused-Kernel-Packages "true";
Unattended-Upgrade::Remove-Unused-Dependencies "true";
Unattended-Upgrade::Automatic-Reboot "false";
EOF

  systemctl enable --now apt-daily.timer apt-daily-upgrade.timer unattended-upgrades.service 2>&1 || true
fi
append_cmd "${OUT_UPDATES}" "20auto-upgrades" cat /etc/apt/apt.conf.d/20auto-upgrades
append_cmd "${OUT_UPDATES}" "51bugema-security-updates" cat /etc/apt/apt.conf.d/51bugema-security-updates
append_cmd "${OUT_UPDATES}" "APT Sources" bash -c "cat /etc/apt/sources.list /etc/apt/sources.list.d/* 2>&1 || true"
append_cmd "${OUT_UPDATES}" "APT Timers" systemctl list-timers apt-daily.timer apt-daily-upgrade.timer --no-pager
append_cmd "${OUT_UPDATES}" "Unattended Upgrades Service" systemctl status unattended-upgrades --no-pager
append_cmd "${OUT_UPDATES}" "Unattended Upgrades Dry-Run" unattended-upgrades --dry-run --debug

# 6. AppArmor Status and Profiles
OUT_AA="${EVIDENCE_DIR}/05-apparmor-status.txt"
run_section "${OUT_AA}" "AppArmor Kernel and Profile Inspection"
append_cmd "${OUT_AA}" "AppArmor Kernel Parameter" cat /sys/module/apparmor/parameters/enabled
append_cmd "${OUT_AA}" "SecurityFS Mount & Contents" ls -la /sys/kernel/security
append_cmd "${OUT_AA}" "AppArmor Status (aa-status)" aa-status
append_cmd "${OUT_AA}" "AppArmor Service Status" systemctl status apparmor --no-pager
append_cmd "${OUT_AA}" "AppArmor Profile Directory (/etc/apparmor.d)" ls -la /etc/apparmor.d

# 7. System Logs & Service / Network Exposure Audit
OUT_LOGS="${EVIDENCE_DIR}/06-system-logs-audit.txt"
run_section "${OUT_LOGS}" "System Logs, Failed Units, and Auth Events"
append_cmd "${OUT_LOGS}" "Failed Systemd Units" systemctl --failed --no-pager
append_cmd "${OUT_LOGS}" "Journal Errors (Priority <= 3)" journalctl -p 3 -n 40 --no-pager
append_cmd "${OUT_LOGS}" "Journal Warnings (Priority == 4)" journalctl -p 4 -n 30 --no-pager
append_cmd "${OUT_LOGS}" "Sudo Events" journalctl _COMM=sudo -n 20 --no-pager
append_cmd "${OUT_LOGS}" "SSH Daemon Events" journalctl -u ssh -u sshd -n 20 --no-pager
append_cmd "${OUT_LOGS}" "UFW Events" journalctl -u ufw -n 20 --no-pager
append_cmd "${OUT_LOGS}" "Authentication Failures" bash -c "if command -v lastb >/dev/null 2>&1; then lastb -n 20; else journalctl -g 'authentication failure|Failed password|Invalid user' -n 20 --no-pager; fi"

OUT_NET="${EVIDENCE_DIR}/07-network-ports-ssh.txt"
run_section "${OUT_NET}" "Network Interfaces, Listening Sockets, and SSH Policy"
append_cmd "${OUT_NET}" "Network Addresses" ip -brief addr
append_cmd "${OUT_NET}" "Routing Table" ip route
append_cmd "${OUT_NET}" "Listening Sockets" ss -tulpn
append_cmd "${OUT_NET}" "SSH Server Config Directives" bash -c "grep -RnvE '^(#|\s*$)' /etc/ssh/sshd_config /etc/ssh/sshd_config.d/ 2>&1 || true"
append_cmd "${OUT_NET}" "SSH Effective Settings (sshd -T)" bash -c "sshd -T 2>&1 | grep -E '^(port|permitrootlogin|passwordauthentication|pubkeyauthentication|kbdinteractiveauthentication|x11forwarding|maxauthtries|allowusers|allowgroups)|Missing' || true"
append_cmd "${OUT_NET}" "Installed Security & SSH Packages" bash -c "dpkg -l | grep -E 'ufw|apparmor|unattended|openssh|nftables|sudo|rsyslog' || true"

echo "Security configuration and audit complete. Evidence saved to ${EVIDENCE_DIR}"
