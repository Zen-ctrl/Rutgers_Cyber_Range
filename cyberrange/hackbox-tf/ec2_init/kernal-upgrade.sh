#!/usr/bin/env bash
#
# kernal-upgrade.sh — install the 5.8 mainline kernel on the EC2 instance, which
# makes the host vulnerable to Dirty Pipe (CVE-2022-0847), then reboot.
#
# Optional first-boot helper for the AWS track. Only run it on an isolated
# stack with SSH locked to your own IP (see docs/aws-deployment.md and
# SECURITY.md) — a vulnerable, internet-reachable host is a liability.
set -euo pipefail

sleep 20

workdir="/kernal"
base="https://kernel.ubuntu.com/~kernel-ppa/mainline/v5.8/amd64"
debs=(
  "linux-headers-5.8.0-050800_5.8.0-050800.202008022230_all.deb"
  "linux-headers-5.8.0-050800-generic_5.8.0-050800.202008022230_amd64.deb"
  "linux-image-unsigned-5.8.0-050800-generic_5.8.0-050800.202008022230_amd64.deb"
  "linux-modules-5.8.0-050800-generic_5.8.0-050800.202008022230_amd64.deb"
)

sudo mkdir -p "$workdir"
for deb in "${debs[@]}"; do
  sudo wget -c "$base/$deb" -O "$workdir/$deb"
done

sudo dpkg -i "$workdir"/*.deb
sudo rm -rf "$workdir"

# Reboot shortly after this script returns so the new kernel takes effect.
(sleep 2 && sudo reboot) &
