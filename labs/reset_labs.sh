#!/usr/bin/env bash
#
# reset_labs.sh — remove the artifacts the labs create, returning the host
# closer to a clean state. Useful between students or before re-deploying.
#
# This does NOT patch the kernel or undo OS-level package installs; for a truly
# clean slate, revert the VM to a pre-lab snapshot.
#
#   sudo ./reset_labs.sh
# -----------------------------------------------------------------------------

set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
  echo "Run as root: sudo $0" >&2
  exit 1
fi

echo "[*] Removing lab working directory /opt/lab ..."
rm -rf /opt/lab

echo "[*] Removing lab sudoers drop-in ..."
rm -f /etc/sudoers.d/90-rucr-lab

echo "[*] Removing lab cron job ..."
rm -f /etc/cron.d/rucr-lab-backup

echo "[*] Removing lab web app ..."
rm -rf /var/www/html/vulnbox
rm -f /var/www/flag_web.txt

echo "[*] Removing leftover privesc droppings ..."
rm -f /tmp/rootbash /tmp/rucr-* 2>/dev/null || true

echo "[+] Lab artifacts removed. (Kernel and installed packages are left as-is.)"
echo "    For a full reset, revert the VM to a clean snapshot."
