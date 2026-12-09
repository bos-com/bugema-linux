#!/usr/bin/env bash
# Configures and verifies Ubuntu 26.04 LTS workstation administration tasks
# (Activities 3-8) and captures verbatim terminal evidence for Bugema Linux.

set -euo pipefail

HOSTNAME_TARGET="bugema-workstation"
ADMIN_USER=""
DEMO_GROUP="bosc-lab"
DEMO_USER="bosc-student"
EVIDENCE_DIR="${HOME}/bugema-evidence"
INSTALL_PKG="tree"
REMOVE_PKG="htop"
SKIP_UPDATES=0

usage() {
  cat <<'EOF'
Usage: sudo ./bugema-workstation-setup.sh [options]

Options:
  --hostname <name>       Target hostname (default: bugema-workstation)
  --admin-user <user>     Standard user to create/ensure has sudo privileges
  --evidence-dir <dir>    Directory where command evidence logs are saved
  --install-pkg <pkg>     Package to install and keep via APT (default: tree)
  --remove-pkg <pkg>      Package to install then remove via APT (default: htop)
  --skip-updates          Skip apt-get upgrade (still runs apt-get update)
  -h, --help              Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --hostname)
      HOSTNAME_TARGET="${2:?Missing value for --hostname}"
      shift 2
      ;;
    --admin-user)
      ADMIN_USER="${2:?Missing value for --admin-user}"
      shift 2
      ;;
    --evidence-dir)
      EVIDENCE_DIR="${2:?Missing value for --evidence-dir}"
      shift 2
      ;;
    --install-pkg)
      INSTALL_PKG="${2:?Missing value for --install-pkg}"
      shift 2
      ;;
    --remove-pkg)
      REMOVE_PKG="${2:?Missing value for --remove-pkg}"
      shift 2
      ;;
    --skip-updates)
      SKIP_UPDATES=1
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
  echo "Error: run this script with sudo or as root." >&2
  exit 1
fi

mkdir -p "${EVIDENCE_DIR}"

run_and_log() {
  local log_file="$1"
  shift
  local cmd_str="$*"
  {
    echo "\$ ${cmd_str}"
    "$@"
    echo ""
  } | tee -a "${log_file}"
}

# Activity 3: Standard user account and sudo verification
LOG_USER="${EVIDENCE_DIR}/01-user-and-os-verification.txt"
: > "${LOG_USER}"
if [[ -n "${ADMIN_USER}" ]]; then
  if ! id "${ADMIN_USER}" >/dev/null 2>&1; then
    adduser --disabled-password --gecos "Bugema Linux Admin" "${ADMIN_USER}"
    echo "Created user '${ADMIN_USER}'. Set a password interactively with: sudo passwd ${ADMIN_USER}" | tee -a "${LOG_USER}"
  fi
  usermod -aG sudo "${ADMIN_USER}"
  run_and_log "${LOG_USER}" id "${ADMIN_USER}"
fi
run_and_log "${LOG_USER}" cat /etc/os-release
run_and_log "${LOG_USER}" uname -a
run_and_log "${LOG_USER}" getent group sudo

# Activity 4: Hostname, networking, and system updates
LOG_NET="${EVIDENCE_DIR}/02-hostname-network-updates.txt"
: > "${LOG_NET}"
hostnamectl set-hostname "${HOSTNAME_TARGET}"
run_and_log "${LOG_NET}" hostnamectl
run_and_log "${LOG_NET}" ip -brief addr
run_and_log "${LOG_NET}" ip route
run_and_log "${LOG_NET}" resolvectl status
{
  echo "\$ getent hosts archive.ubuntu.com"
  getent hosts archive.ubuntu.com 2>&1 || true
  echo ""
} | tee -a "${LOG_NET}"
run_and_log "${LOG_NET}" apt-get update
if [[ "${SKIP_UPDATES}" -eq 0 ]]; then
  DEBIAN_FRONTEND=noninteractive apt-get upgrade -y 2>&1 | tee -a "${LOG_NET}"
fi

# Activity 5: Linux directory and file management
LOG_FS="${EVIDENCE_DIR}/03-directory-and-file-management.txt"
: > "${LOG_FS}"
DEMO_ROOT="/srv/bugema-workstation-demo"
rm -rf "${DEMO_ROOT}"
mkdir -p "${DEMO_ROOT}"/{docs,scripts,logs,archive}
printf 'Bugema Linux Foundation Workstation\n' > "${DEMO_ROOT}/docs/overview.txt"
cp "${DEMO_ROOT}/docs/overview.txt" "${DEMO_ROOT}/archive/overview.bak"
printf '#!/usr/bin/env bash\necho "Bugema Linux Check OK"\n' > "${DEMO_ROOT}/scripts/check.sh"
mv "${DEMO_ROOT}/scripts/check.sh" "${DEMO_ROOT}/scripts/healthcheck.sh"
ln -sfn "${DEMO_ROOT}/docs/overview.txt" "${DEMO_ROOT}/README-link.txt"
run_and_log "${LOG_FS}" ls -laR "${DEMO_ROOT}"
run_and_log "${LOG_FS}" find "${DEMO_ROOT}" -maxdepth 3
run_and_log "${LOG_FS}" cat "${DEMO_ROOT}/README-link.txt"

# Activity 6: Users, groups, permissions, and ownership
LOG_PERM="${EVIDENCE_DIR}/04-users-groups-permissions.txt"
: > "${LOG_PERM}"
groupadd -f "${DEMO_GROUP}"
if ! id "${DEMO_USER}" >/dev/null 2>&1; then
  useradd -m -s /bin/bash -G "${DEMO_GROUP}" "${DEMO_USER}"
else
  usermod -aG "${DEMO_GROUP}" "${DEMO_USER}"
fi
SHARED_DIR="${DEMO_ROOT}/shared"
mkdir -p "${SHARED_DIR}"
chown "root:${DEMO_GROUP}" "${SHARED_DIR}"
chmod 2770 "${SHARED_DIR}"
touch "${SHARED_DIR}/lab-notes.txt"
chown "${DEMO_USER}:${DEMO_GROUP}" "${SHARED_DIR}/lab-notes.txt"
chmod 0640 "${SHARED_DIR}/lab-notes.txt"
run_and_log "${LOG_PERM}" id "${DEMO_USER}"
run_and_log "${LOG_PERM}" getent group "${DEMO_GROUP}"
run_and_log "${LOG_PERM}" ls -ld "${SHARED_DIR}"
run_and_log "${LOG_PERM}" ls -l "${SHARED_DIR}/lab-notes.txt"
run_and_log "${LOG_PERM}" stat "${SHARED_DIR}/lab-notes.txt"

# Activity 7: Software installation and removal via APT
LOG_APT="${EVIDENCE_DIR}/05-apt-package-management.txt"
: > "${LOG_APT}"
DEBIAN_FRONTEND=noninteractive apt-get install -y "${INSTALL_PKG}" "${REMOVE_PKG}" 2>&1 | tee -a "${LOG_APT}"
run_and_log "${LOG_APT}" dpkg -l "${INSTALL_PKG}" "${REMOVE_PKG}"
run_and_log "${LOG_APT}" which "${INSTALL_PKG}"
DEBIAN_FRONTEND=noninteractive apt-get remove -y "${REMOVE_PKG}" 2>&1 | tee -a "${LOG_APT}"
DEBIAN_FRONTEND=noninteractive apt-get autoremove -y 2>&1 | tee -a "${LOG_APT}"
{
  echo "\$ dpkg -s ${REMOVE_PKG} (expecting non-installed/deinstall status)"
  dpkg -s "${REMOVE_PKG}" 2>&1 || true
  echo ""
} | tee -a "${LOG_APT}"

# Activity 8: OpenSSH installation, firewall rule, and connectivity check
LOG_SSH="${EVIDENCE_DIR}/06-ssh-configuration-and-test.txt"
: > "${LOG_SSH}"
DEBIAN_FRONTEND=noninteractive apt-get install -y openssh-server ufw 2>&1 | tee -a "${LOG_SSH}"
systemctl enable --now ssh
ufw allow OpenSSH
ufw --force enable
run_and_log "${LOG_SSH}" systemctl status ssh --no-pager
run_and_log "${LOG_SSH}" ss -tulpn
run_and_log "${LOG_SSH}" ufw status verbose

TARGET_SSH_USER="${SUDO_USER:-${ADMIN_USER:-root}}"
TARGET_SSH_HOME="$(getent passwd "${TARGET_SSH_USER}" | cut -d: -f6)"
if [[ -n "${TARGET_SSH_HOME}" && "${TARGET_SSH_USER}" != "root" ]]; then
  TARGET_SSH_GROUP="$(id -gn "${TARGET_SSH_USER}")"
  SSH_DIR="${TARGET_SSH_HOME}/.ssh"
  mkdir -p "${SSH_DIR}"
  chmod 700 "${SSH_DIR}"
  chown "${TARGET_SSH_USER}:${TARGET_SSH_GROUP}" "${SSH_DIR}"
  if [[ ! -f "${SSH_DIR}/id_ed25519" ]]; then
    sudo -u "${TARGET_SSH_USER}" ssh-keygen -t ed25519 -N "" -f "${SSH_DIR}/id_ed25519" -C "${TARGET_SSH_USER}@${HOSTNAME_TARGET}"
  fi
  cat "${SSH_DIR}/id_ed25519.pub" >> "${SSH_DIR}/authorized_keys"
  sort -u "${SSH_DIR}/authorized_keys" -o "${SSH_DIR}/authorized_keys"
  chmod 600 "${SSH_DIR}/authorized_keys"
  chown -R "${TARGET_SSH_USER}:${TARGET_SSH_GROUP}" "${SSH_DIR}"
  {
    echo "\$ sudo -u ${TARGET_SSH_USER} ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new ${TARGET_SSH_USER}@localhost 'hostname && whoami && uptime'"
    sudo -u "${TARGET_SSH_USER}" ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new "${TARGET_SSH_USER}@localhost" 'hostname && whoami && uptime'
    echo ""
  } | tee -a "${LOG_SSH}"
fi

if [[ -n "${SUDO_USER:-}" ]]; then
  chown -R "${SUDO_USER}:$(id -gn "${SUDO_USER}")" "${EVIDENCE_DIR}"
fi

echo "Completed workstation setup and captured evidence in: ${EVIDENCE_DIR}"
