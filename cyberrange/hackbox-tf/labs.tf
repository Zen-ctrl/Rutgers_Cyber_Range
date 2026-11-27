# ===========================================================================
# Optional: deploy the kernel-independent privilege-escalation labs onto the
# instance. Guarded by var.deploy_labs (default false).
#
# Only labs 01-05 are deployed here:
#   * They are kernel-independent, so they work on the patched cloud AMI
#     (unlike the Dirty Pipe lab, which needs a 5.8-5.16 kernel).
#   * The web lab (06) is skipped because it installs Apache, which would
#     conflict with the Nginx server this stack already runs on port 80.
#
# SECURITY: enabling this intentionally weakens the host. Only do it on an
# isolated training account with admin_cidr locked to your own IP.
# ===========================================================================

resource "null_resource" "deploy_labs" {
  count = var.deploy_labs ? 1 : 0

  # Re-run if the toggle changes. To re-provision after editing the labs,
  # taint this resource: terraform taint 'null_resource.deploy_labs[0]'
  triggers = {
    enabled = tostring(var.deploy_labs)
  }

  # Upload the labs directory (repo-root/labs) to the instance.
  provisioner "file" {
    connection {
      host        = aws_eip.ec2.public_ip
      user        = "ubuntu"
      type        = "ssh"
      private_key = tls_private_key.ssh.private_key_pem
      timeout     = "2m"
    }
    source      = "../../labs"
    destination = "/home/ubuntu"
  }

  # Run each privesc lab's Ansible playbook as root.
  provisioner "remote-exec" {
    connection {
      host        = aws_eip.ec2.public_ip
      user        = "ubuntu"
      type        = "ssh"
      private_key = tls_private_key.ssh.private_key_pem
      timeout     = "5m"
    }
    inline = [
      "echo '[*] Deploying privesc labs 01-05...'",
      "sudo ansible-playbook /home/ubuntu/labs/01-suid-privesc/deploy.yml",
      "sudo ansible-playbook /home/ubuntu/labs/02-sudo-misconfig/deploy.yml",
      "sudo ansible-playbook /home/ubuntu/labs/03-cron-privesc/deploy.yml",
      "sudo ansible-playbook /home/ubuntu/labs/04-capabilities-privesc/deploy.yml",
      "sudo ansible-playbook /home/ubuntu/labs/05-path-hijack/deploy.yml",
      "echo '[+] Labs 01-05 deployed. Log in as an unprivileged user to attack them.'"
    ]
  }

  # Only provision after the base instance setup has finished.
  depends_on = [
    null_resource.custom-configs
  ]
}
