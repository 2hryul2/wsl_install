#!/usr/bin/env bash
set -euo pipefail

HOSTNAME_VALUE="ubuntulab"
USERNAME_VALUE="labadmin"
PASSWORD_VALUE="ChangeMeNow!"
AUTH_MODE="password"
PACKAGES_PATH=""
ENABLE_SSH=0
MINIMIZE=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --hostname) HOSTNAME_VALUE="$2"; shift 2 ;;
    --username) USERNAME_VALUE="$2"; shift 2 ;;
    --password) PASSWORD_VALUE="$2"; shift 2 ;;
    --auth-mode) AUTH_MODE="$2"; shift 2 ;;
    --packages-path) PACKAGES_PATH="$2"; shift 2 ;;
    --enable-ssh) ENABLE_SSH=1; shift 1 ;;
    --minimize) MINIMIZE=1; shift 1 ;;
    *) echo "Unknown argument: $1" >&2; exit 1 ;;
  esac
done

if [[ "$(id -u)" -ne 0 ]]; then
  echo "bootstrap_common.sh must run as root." >&2
  exit 1
fi

echo "Configuring hostname: ${HOSTNAME_VALUE}"
echo "${HOSTNAME_VALUE}" > /etc/hostname
hostname "${HOSTNAME_VALUE}" || true

if ! id -u "${USERNAME_VALUE}" >/dev/null 2>&1; then
  echo "Creating user: ${USERNAME_VALUE}"
  useradd -m -s /bin/bash "${USERNAME_VALUE}"
fi

echo "${USERNAME_VALUE}:${PASSWORD_VALUE}" | chpasswd
usermod -aG sudo "${USERNAME_VALUE}"

if [[ -n "${PACKAGES_PATH}" && -d "${PACKAGES_PATH}" ]]; then
  shopt -s nullglob
  debs=("${PACKAGES_PATH}"/*.deb)
  if [[ "${#debs[@]}" -gt 0 ]]; then
    echo "Installing offline deb packages from: ${PACKAGES_PATH}"
    dpkg -i "${debs[@]}" || apt-get -f install -y
  else
    echo "No .deb files found in ${PACKAGES_PATH}. Skipping package install."
  fi
  shopt -u nullglob
else
  echo "Package path not available. Skipping offline package install."
fi

if [[ "${ENABLE_SSH}" -eq 1 ]]; then
  mkdir -p /var/run/sshd
  if [[ -f /etc/ssh/sshd_config ]]; then
    sed -i 's/^#\?Port .*/Port 22/' /etc/ssh/sshd_config
    sed -i 's/^#\?PasswordAuthentication .*/PasswordAuthentication yes/' /etc/ssh/sshd_config
    sed -i 's/^#\?PubkeyAuthentication .*/PubkeyAuthentication yes/' /etc/ssh/sshd_config
    sed -i 's/^#\?PermitRootLogin .*/PermitRootLogin no/' /etc/ssh/sshd_config
  fi

  if [[ "${AUTH_MODE}" == "key" ]]; then
    sed -i 's/^#\?PasswordAuthentication .*/PasswordAuthentication no/' /etc/ssh/sshd_config
  fi

  if command -v service >/dev/null 2>&1; then
    service ssh restart || service ssh start || true
  fi
fi

if [[ "${MINIMIZE}" -eq 1 ]]; then
  echo "Applying basic capacity minimization..."
  rm -rf /var/cache/apt/archives/*.deb || true
  rm -rf /var/lib/apt/lists/* || true
  find /usr/share/doc -mindepth 1 -maxdepth 1 -type d -exec rm -rf {} + || true
fi

echo "Bootstrap completed."
