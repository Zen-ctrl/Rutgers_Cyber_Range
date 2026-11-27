# Troubleshooting

Common problems on both tracks, and how to fix them.

---

## Bare-metal / VM track

### The exploit runs but I don't get root

- **Kernel out of range.** Run `uname -r`. Dirty Pipe only affects **5.8** up to
  (not including) **5.16.11 / 5.15.25 / 5.10.102**. If your kernel is below 5.8
  or at/above a patched version, the exploit cannot work.
  - Too new/patched: you are testing a fixed system — that's the remediation
    lesson, not a bug.
  - Too old (e.g. RHEL/Fedora with a pre-5.8 kernel): build a vulnerable kernel.
    On the Red Hat track, `main_redhat.yml` downloads kernel source and
    `kernel_change_4.8.sh` builds it (adjust the version for a 5.8+ kernel).
- **Didn't `exit` the previous root shell.** `exploit-1` may need you to `exit`
  twice. Confirm your shell with `whoami` / `id`.

### `./compile.sh: Permission denied`

Make it executable first: `chmod +x compile.sh && ./compile.sh`.

### `gcc: command not found` when compiling

Install build tools: `sudo apt install -y gcc make git` (Debian/Ubuntu) or
`sudo dnf install -y gcc make git` (Fedora/RHEL). The playbook installs these,
so re-run it if you skipped that step.

### Ansible: "could not create user" / only one weird user appears

Check `users.txt` — it must contain **one username per line** and nothing else
(no brackets, quotes, or comments). The playbooks read it with
`lookup('file', 'users.txt').splitlines()`, so each line becomes one account.

### `cat /var/www/restricted.txt` → Permission denied (as a lab user)

That is correct — the flag is `0640 root:root` on purpose. You can only read it
after escalating to root.

### Playbook fails on `iptables` task

The `ansible.builtin.iptables` module needs the `iptables` binary present
(standard on Ubuntu). If you are in a minimal container it may be missing:
`sudo apt install -y iptables`. Note these rules are not persisted across reboot
unless you install `iptables-persistent`.

---

## AWS cloud track

### `terraform apply` fails on the remote-exec / SSH provisioner

The provisioners SSH in as `ubuntu`. Common causes:

- **`admin_cidr` doesn't include your IP**, so Terraform's own SSH is blocked.
  Temporarily the provisioner connects over the public IP — ensure the security
  group allows your current IP on 22. Re-check `admin_cidr`.
- **Instance still booting.** The init script `sleep`s briefly; if SSH times out
  (`timeout = "2m"`), `terraform apply` again — provisioners are idempotent via
  their file-hash triggers.

### `InvalidAMIID.NotFound` or the instance won't launch

AMI IDs are **region-specific**. The default `ec2-ami` is for `us-east-1`. If
you changed `main_region`, set `ec2-ami` to an Ubuntu AMI in that region (EC2
console → AMIs, or `aws ec2 describe-images --owners 099720109477`).

### "UnauthorizedOperation" / access denied during apply

Your AWS credentials lack permissions to create VPC/EC2/IAM resources. Use an
account/role with sufficient rights, and confirm with
`aws sts get-caller-identity`.

### I can't SSH in after deploy

- Use the key Terraform generated: `hackerbox-live-key.pem` in the working dir
  (`chmod 600` it first), user `ubuntu`, host = the `intance_public_ip` output.
- Or skip SSH entirely and use SSM:
  `aws ssm start-session --target <instance-id>`.

### The cloud instance isn't vulnerable to Dirty Pipe

Expected — the default AMI's kernel is patched. See the "make the cloud host
vulnerable" section of [aws-deployment.md](aws-deployment.md). Only do this on
an isolated stack with SSH locked to your IP.

### I'm still being billed

Run `terraform destroy` in `cyberrange/hackbox-tf` and confirm in the console
that the EC2 instance, Elastic IP, and NAT/EIP (if any) are gone. An unreleased
Elastic IP can incur a small charge even with no instance.

---

## Still stuck?

Open an issue in the repository describing what you ran, what you expected, and
the exact error output. Do not paste secrets (keys, tokens) — describe where the
problem is instead. See [SECURITY.md](../SECURITY.md).
