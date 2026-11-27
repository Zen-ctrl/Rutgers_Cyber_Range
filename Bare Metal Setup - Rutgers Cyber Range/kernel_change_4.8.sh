#!/usr/bin/env bash
#
# kernel_change_4.8.sh
# -----------------------------------------------------------------------------
# Builds and installs Linux kernel 4.8 from the source tarball that
# main_redhat.yml downloads (linux-4.8.tar.xz), then reboots into it.
#
# WHY: Dirty Pipe (CVE-2022-0847) only affects kernels >= 5.8. This script is
# the opposite move -- it is kept for Red Hat / Fedora hosts that need a
# specific older kernel for a different exercise, or as a template for swapping
# kernels on the range. To make a box *vulnerable* to Dirty Pipe instead, build
# a 5.8-5.15 kernel (adjust KERNEL_VERSION / the source URL in main_redhat.yml).
#
# PREREQUISITES (RHEL/Fedora): a compiler toolchain and kernel build deps, e.g.
#   sudo dnf groupinstall "Development Tools"
#   sudo dnf install ncurses-devel bc openssl-devel elfutils-libelf-devel \
#                    flex bison
#
# NOTE: `make oldconfig` is interactive -- it will prompt for choices about new
# config options. Building a kernel takes a long time and significant disk.
#
# Run this AFTER main_redhat.yml has completed.
# -----------------------------------------------------------------------------

set -euo pipefail

KERNEL_VERSION="linux-4.8"
KERNEL_TARBALL="${KERNEL_VERSION}.tar.xz"

if [[ ! -f "${KERNEL_TARBALL}" ]]; then
    echo "ERROR: ${KERNEL_TARBALL} not found in $(pwd)." >&2
    echo "Run main_redhat.yml first (it downloads the tarball), or fetch it:" >&2
    echo "  wget https://cdn.kernel.org/pub/linux/kernel/v4.x/${KERNEL_TARBALL}" >&2
    exit 1
fi

echo "This will build and install ${KERNEL_VERSION} and then REBOOT the host."
read -r -p "Continue? [y/N] " reply
if [[ ! "${reply}" =~ ^[Yy]$ ]]; then
    echo "Aborted."
    exit 0
fi

# Extract the source (note the correct .tar.xz filename -- the original script
# tried to untar a path that did not exist).
tar xvf "${KERNEL_TARBALL}"
cd "${KERNEL_VERSION}"

# Carry over the running kernel's config and answer prompts for new options.
sudo make oldconfig

# Build + install modules, kernel image, and initramfs.
sudo make -j"$(nproc)"
sudo make modules_install
sudo make install

# Regenerate the GRUB2 config so the new kernel is bootable (RHEL/Fedora path).
sudo grub2-mkconfig -o /boot/grub2/grub.cfg

echo "Build complete. Rebooting into ${KERNEL_VERSION}..."
sudo reboot
