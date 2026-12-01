# -*- mode: ruby -*-
# vi: set ft=ruby :
#
# Rutgers Scarlet Castle Cyber Range — one-command local lab VM.
#
#   vagrant up        # build the box and deploy all kernel-independent labs
#   vagrant ssh       # log in (user: vagrant) and start attacking
#   vagrant destroy   # tear it down
#
# The VM is placed on a HOST-ONLY private network so the intentionally
# vulnerable box is not reachable from the internet or your LAN. See SECURITY.md.
#
# NOTE: this box runs a patched kernel, so the labs deployed here are the
# kernel-independent ones (01-10). The Dirty Pipe exercise needs a specific
# kernel — use the dedicated OVA for that (see docs/bare-metal-lab.md).

Vagrant.configure("2") do |config|
  config.vm.box = "bento/ubuntu-22.04"
  config.vm.hostname = "scarlet-castle"

  # Host-only network — keeps the vulnerable host isolated.
  config.vm.network "private_network", type: "dhcp"

  config.vm.provider "virtualbox" do |vb|
    vb.name = "scarlet-castle-cyber-range"
    vb.memory = 2048
    vb.cpus = 2
  end

  # Install Ansible and deploy the labs.
  config.vm.provision "shell", inline: <<-SHELL
    set -e
    export DEBIAN_FRONTEND=noninteractive
    apt-get update
    apt-get install -y ansible gcc
    echo "[*] Deploying all kernel-independent labs..."
    cd /vagrant/labs
    ./lab_launcher.sh deploy all
    echo
    echo "[+] Labs deployed. 'vagrant ssh' in, then attack as the 'vagrant' user"
    echo "    (or 'su - student01', password 'root'). Flags: labs/check_flags.sh"
  SHELL
end
