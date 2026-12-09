#!/usr/bin/env bash
# Bugema Linux Workstation Functional & Security QA Test Suite
# Executes 6 automated functional tests covering:
#   FT-01 Networking and Firewall Readiness
#   FT-02 Package Management and Integrity (APT/dpkg)
#   FT-03 User Permissions and Privilege Isolation
#   FT-04 Automatic Security Updates Configuration and Simulation
#   FT-05 System Operation, Services, Resources, and AppArmor MAC
#   FT-06 System Logging and Authentication Audit Trail

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
EVIDENCE_FILE="${REPO_ROOT}/docs/testing/evidence/qa-test-run.txt"

mkdir -p "$(dirname "${EVIDENCE_FILE}")"

PASS_COUNT=0
FAIL_COUNT=0
WARN_COUNT=0

log_line() {
  echo "$*" | tee -a "${EVIDENCE_FILE}"
}

record_result() {
  local test_id="$1"
  local status="$2"
  local details="$3"
  case "${status}" in
    PASS) PASS_COUNT=$((PASS_COUNT + 1)) ;;
    FAIL) FAIL_COUNT=$((FAIL_COUNT + 1)) ;;
    WARN) WARN_COUNT=$((WARN_COUNT + 1)) ;;
  esac
  log_line "[${status}] ${test_id}: ${details}"
}

: > "${EVIDENCE_FILE}"
log_line "========================================================================"
log_line "Bugema Linux Workstation Functional & Security QA Test Run"
log_line "Timestamp : $(date -Is)"
log_line "Host      : $(hostname)"
log_line "OS        : $(grep '^PRETTY_NAME=' /etc/os-release | cut -d= -f2- | tr -d '"')"
log_line "Kernel    : $(uname -r)"
log_line "========================================================================"

# FT-01: Networking & Firewall
log_line ""
log_line "--- [FT-01] Networking & Firewall Verification ---"
if ip -brief link show up | grep -qv '^lo\b'; then
  DEFAULT_GW="$(ip route show default | awk '{print $3; exit}')"
  DNS_OK=0
  if getent hosts http.kali.org >/dev/null 2>&1 || getent hosts archive.ubuntu.com >/dev/null 2>&1; then
    DNS_OK=1
  fi
  UFW_STATUS="$(ufw status 2>&1 | head -n 1 || true)"
  log_line "Default gateway: ${DEFAULT_GW:-none}"
  log_line "DNS resolution : ${DNS_OK}"
  log_line "UFW status     : ${UFW_STATUS}"
  if [[ -n "${DEFAULT_GW}" && "${DNS_OK}" -eq 1 && "${UFW_STATUS}" == "Status: active" ]]; then
    record_result "FT-01" "PASS" "Active network interface, default route (${DEFAULT_GW}), DNS resolution, and active UFW firewall verified."
  elif [[ -n "${DEFAULT_GW}" && "${DNS_OK}" -eq 1 ]]; then
    record_result "FT-01" "WARN" "Network connectivity and DNS pass, but UFW is not active (${UFW_STATUS})."
  else
    record_result "FT-01" "FAIL" "Missing default gateway or DNS resolution failure."
  fi
else
  record_result "FT-01" "FAIL" "No non-loopback network interface is UP."
fi

# FT-02: Package Management (APT + dpkg)
log_line ""
log_line "--- [FT-02] Package Management & Integrity (APT/dpkg) ---"
TEST_PKG="hello"
WAS_INSTALLED=0
if dpkg-query -W -f='${Status}' "${TEST_PKG}" 2>/dev/null | grep -q "install ok installed"; then
  WAS_INSTALLED=1
fi

APT_CHECK_OK=0
if apt-get check >/dev/null 2>&1; then
  APT_CHECK_OK=1
fi

PKG_CYCLE_OK=0
if [[ "${APT_CHECK_OK}" -eq 1 ]]; then
  if [[ "${WAS_INSTALLED}" -eq 0 ]]; then
    if DEBIAN_FRONTEND=noninteractive apt-get install -y -qq "${TEST_PKG}" >/dev/null 2>&1 \
      && command -v "${TEST_PKG}" >/dev/null 2>&1 \
      && dpkg -V "${TEST_PKG}" >/dev/null 2>&1 \
      && DEBIAN_FRONTEND=noninteractive apt-get remove -y -qq "${TEST_PKG}" >/dev/null 2>&1; then
      PKG_CYCLE_OK=1
    fi
  else
    if command -v "${TEST_PKG}" >/dev/null 2>&1 && dpkg -V "${TEST_PKG}" >/dev/null 2>&1; then
      PKG_CYCLE_OK=1
    fi
  fi
fi

log_line "apt-get check  : ${APT_CHECK_OK} (1=ok)"
log_line "dpkg/apt cycle : ${PKG_CYCLE_OK} (1=ok, package=${TEST_PKG}, preinstalled=${WAS_INSTALLED})"
if [[ "${APT_CHECK_OK}" -eq 1 && "${PKG_CYCLE_OK}" -eq 1 ]]; then
  record_result "FT-02" "PASS" "APT dependency tree clean and ${TEST_PKG} install/verify/cleanup lifecycle succeeded."
else
  record_result "FT-02" "FAIL" "APT check or package lifecycle verification failed."
fi

# FT-03: Permissions & Privilege Isolation
log_line ""
log_line "--- [FT-03] Permissions & Privilege Isolation ---"
SHADOW_PERMS="$(stat -c '%a:%U:%G' /etc/shadow)"
SUDOERS_PERMS="$(stat -c '%a:%U:%G' /etc/sudoers)"
TMP_PERM_DIR="$(mktemp -d /tmp/bugema-qa-perm.XXXXXX)"
chmod 2770 "${TMP_PERM_DIR}"
touch "${TMP_PERM_DIR}/secret.txt"
chmod 0640 "${TMP_PERM_DIR}/secret.txt"

UNPRIV_READ_SHADOW=0
if su -s /bin/sh nobody -c "cat /etc/shadow" >/dev/null 2>&1; then
  UNPRIV_READ_SHADOW=1
fi
UNPRIV_READ_SECRET=0
if su -s /bin/sh nobody -c "cat '${TMP_PERM_DIR}/secret.txt'" >/dev/null 2>&1; then
  UNPRIV_READ_SECRET=1
fi
DIR_MODE="$(stat -c '%a' "${TMP_PERM_DIR}")"
rm -rf "${TMP_PERM_DIR}"

log_line "/etc/shadow perms : ${SHADOW_PERMS}"
log_line "/etc/sudoers perms: ${SUDOERS_PERMS}"
log_line "nobody read shadow: ${UNPRIV_READ_SHADOW} (expected 0)"
log_line "nobody read 0640  : ${UNPRIV_READ_SECRET} (expected 0)"
log_line "setgid dir mode   : ${DIR_MODE} (expected 2770)"

if [[ "${SHADOW_PERMS}" =~ ^(640|600):root:(shadow|root)$ ]] \
  && [[ "${SUDOERS_PERMS}" == "440:root:root" ]] \
  && [[ "${UNPRIV_READ_SHADOW}" -eq 0 ]] \
  && [[ "${UNPRIV_READ_SECRET}" -eq 0 ]] \
  && [[ "${DIR_MODE}" == "2770" ]]; then
  record_result "FT-03" "PASS" "Auth file permissions, setgid directory mode (2770), and unprivileged read isolation verified."
else
  record_result "FT-03" "FAIL" "Permission or privilege isolation check failed."
fi

# FT-04: Automatic Security Updates
log_line ""
log_line "--- [FT-04] Automatic Security Updates ---"
AUTO_UPGRADE_CFG="/etc/apt/apt.conf.d/20auto-upgrades"
TIMER_ACTIVE=0
if systemctl is-enabled apt-daily-upgrade.timer >/dev/null 2>&1; then
  TIMER_ACTIVE=1
fi
DRY_RUN_OK=0
if unattended-upgrades --dry-run >/dev/null 2>&1; then
  DRY_RUN_OK=1
fi
log_line "Config exists  : $(test -f "${AUTO_UPGRADE_CFG}" && echo yes || echo no)"
log_line "Upgrade timer  : ${TIMER_ACTIVE} (1=enabled)"
log_line "Dry-run status : ${DRY_RUN_OK} (1=exit 0)"
if [[ -f "${AUTO_UPGRADE_CFG}" && "${TIMER_ACTIVE}" -eq 1 && "${DRY_RUN_OK}" -eq 1 ]]; then
  record_result "FT-04" "PASS" "unattended-upgrades configured, apt-daily-upgrade.timer enabled, and dry-run exited 0."
else
  record_result "FT-04" "FAIL" "Automatic security update configuration, timer, or dry-run failed."
fi

# FT-05: System Operation, Resources & AppArmor MAC
log_line ""
log_line "--- [FT-05] System Operation, Resources & AppArmor MAC ---"
ROOT_USE_PCT="$(df -P / | awk 'NR==2 {gsub("%",""); print $5}')"
FAILED_UNITS="$(systemctl --failed --no-legend | wc -l)"
AA_KERNEL="$(cat /sys/module/apparmor/parameters/enabled 2>/dev/null || echo 'missing')"
log_line "Root disk usage: ${ROOT_USE_PCT}%"
log_line "Failed units   : ${FAILED_UNITS}"
log_line "AppArmor kernel: ${AA_KERNEL}"

if [[ "${ROOT_USE_PCT}" -lt 85 && "${FAILED_UNITS}" -eq 0 && "${AA_KERNEL}" == "Y" ]]; then
  record_result "FT-05" "PASS" "Disk usage healthy (${ROOT_USE_PCT}%), zero failed systemd units, and AppArmor enabled."
elif [[ "${ROOT_USE_PCT}" -lt 85 ]]; then
  record_result "FT-05" "WARN" "Disk usage healthy (${ROOT_USE_PCT}%), but ${FAILED_UNITS} failed systemd unit(s) and AppArmor kernel enabled=${AA_KERNEL}."
else
  record_result "FT-05" "FAIL" "Root filesystem usage exceeds threshold (${ROOT_USE_PCT}%)."
fi

# FT-06: System Logging & Audit Trail
log_line ""
log_line "--- [FT-06] System Logging & Audit Trail ---"
JOURNAL_ACTIVE=0
if systemctl is-active systemd-journald >/dev/null 2>&1; then
  JOURNAL_ACTIVE=1
fi
JOURNAL_VERIFY=0
if journalctl --verify >/dev/null 2>&1; then
  JOURNAL_VERIFY=1
fi
log_line "journald active: ${JOURNAL_ACTIVE}"
log_line "journal verify : ${JOURNAL_VERIFY}"
if [[ "${JOURNAL_ACTIVE}" -eq 1 && "${JOURNAL_VERIFY}" -eq 1 ]]; then
  record_result "FT-06" "PASS" "systemd-journald active and journal integrity verification passed."
elif [[ "${JOURNAL_ACTIVE}" -eq 1 ]]; then
  record_result "FT-06" "WARN" "systemd-journald active, but journalctl --verify reported warnings."
else
  record_result "FT-06" "FAIL" "systemd-journald is not active."
fi

log_line ""
log_line "========================================================================"
log_line "SUMMARY: PASS=${PASS_COUNT} WARN=${WARN_COUNT} FAIL=${FAIL_COUNT}"
log_line "========================================================================"

if [[ "${FAIL_COUNT}" -gt 0 ]]; then
  exit 1
fi
