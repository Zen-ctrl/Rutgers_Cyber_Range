#!/usr/bin/env bash
#
# linux-installer.sh
# -----------------------------------------------------------------------------
# Installs Ansible (and its prerequisites) on the target VM so you can run the
# provisioning playbooks (main_debian.yml / main_redhat.yml).
#
# It detects the host's package manager (apt, dnf, or yum) so the same script
# works on Ubuntu/Debian and Fedora/RHEL. Run it on the target itself:
#
#   chmod +x linux-installer.sh
#   ./linux-installer.sh
# -----------------------------------------------------------------------------

set -euo pipefail

SUDO=""
if [[ "${EUID}" -ne 0 ]]; then
    SUDO="sudo"
fi

install_with_apt() {
    echo "[*] Detected apt (Debian/Ubuntu)."
    ${SUDO} apt-get update -y
    ${SUDO} apt-get install -y python3 python3-pip ansible unzip
}

install_with_dnf() {
    echo "[*] Detected dnf (Fedora/RHEL 8+)."
    ${SUDO} dnf install -y python3 python3-pip ansible unzip
}

install_with_yum() {
    echo "[*] Detected yum (older RHEL/CentOS)."
    ${SUDO} yum install -y python3 python3-pip unzip
    # Older yum repos may not package Ansible; fall back to pip.
    ${SUDO} yum install -y ansible || python3 -m pip install --user ansible
}

if command -v apt-get >/dev/null 2>&1; then
    install_with_apt
elif command -v dnf >/dev/null 2>&1; then
    install_with_dnf
elif command -v yum >/dev/null 2>&1; then
    install_with_yum
else
    echo "ERROR: no supported package manager (apt/dnf/yum) found." >&2
    exit 1
fi

echo
echo "[+] Done. Verify with:"
echo "    ansible --version"
