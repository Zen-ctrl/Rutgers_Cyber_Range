# Rutgers Scarlet Castle Cyber Range

A hands-on, **deliberately vulnerable** Linux lab for learning the full arc of a
security engagement: reconnaissance, enumeration, exploitation, privilege
escalation, web attacks, and the defensive work of detecting it all in the logs.

It ships with a suite of **self-contained labs** — five Linux privilege-escalation
scenarios, a vulnerable web app, and the flagship kernel exploit
**CVE-2022-0847 ("Dirty Pipe")** — each with a student guide, a full solution, and
a capture-the-flag flag you can self-verify. Run it as a local virtual machine
(the *bare-metal track*) or stand it up in AWS with Terraform (the *cloud track*).

**New here?** Start with the [Getting Started guide](docs/guides/00-getting-started.md).

> ### ⚠️ Read this first
> This range ships with real, exploitable weaknesses **on purpose**. It is for
> **authorized, educational use on isolated infrastructure only**. Never expose
> it to the public internet or a network you care about, never reuse its
> passwords or keys, and never point these techniques at systems you do not own
> or have written permission to test. See **[SECURITY.md](SECURITY.md)**.

---

## What you will learn

By working through the range you will practice:

1. **Reconnaissance & enumeration** — discovering a host's services, users, permissions, and open ports (`nmap`, `ss`, `curl`), using a repeatable [methodology](docs/guides/linux-privesc-methodology.md).
2. **Privilege escalation** — six distinct techniques: SUID abuse, sudo misconfiguration, cron, Linux capabilities, PATH hijacking, and a real kernel CVE.
3. **Web exploitation** — command injection and local file inclusion against a deliberately vulnerable app, following an [OWASP-style method](docs/guides/web-app-testing.md).
4. **Vulnerability analysis** — confirming a kernel is in the affected range for CVE-2022-0847 and understanding *why* it works.
5. **Capturing proof** — reading root-only "flags" an unprivileged user cannot, and self-verifying them.
6. **Detection & defense** — finding attacker footprints in `auth.log`, `auditd`, kernel logs, and CloudWatch, and remediating each weakness (the [blue-team guide](docs/guides/detection-and-logging.md)).

These map directly onto the MITRE ATT&CK and Cyber Kill Chain models, which the
[instructor guide](docs/instructor-guide.md) discusses.

## Hands-on labs

The heart of the range. Most labs are **kernel-independent**, so they work on any
Linux VM. Each has a guide, a solution, and a flag.

| # | Lab | Technique | Difficulty |
|---|-----|-----------|:---:|
| 01 | [SUID binary privesc](labs/01-suid-privesc/guide.md) | GTFOBins / setuid abuse | ⭐ |
| 02 | [Sudo misconfiguration](labs/02-sudo-misconfig/guide.md) | shell escapes via `sudo` | ⭐ |
| 03 | [Cron privesc](labs/03-cron-privesc/guide.md) | world-writable root cron job | ⭐⭐ |
| 04 | [Capabilities privesc](labs/04-capabilities-privesc/guide.md) | `cap_setuid` on an interpreter | ⭐⭐ |
| 05 | [PATH hijacking](labs/05-path-hijack/guide.md) | relative command + `$PATH` | ⭐⭐⭐ |
| 06 | [Web exploitation (VulnBox)](labs/06-web-exploitation/guide.md) | cmd injection, LFI, SQLi, XSS | ⭐⭐⭐ |
| 07 | [Detection / blue team](labs/07-detection-blueteam/guide.md) | auditd — *detect* the attacks | ⭐⭐⭐ |
| 08 | [Writable /etc/passwd](labs/08-writable-passwd/guide.md) | add a UID-0 account | ⭐⭐ |
| 09 | [LD_PRELOAD via sudo](labs/09-ld-preload/guide.md) | `env_keep` + shared library | ⭐⭐⭐ |
| 10 | [Binary exploitation](labs/10-binary-exploitation/guide.md) | stack overflow → ret2win | ⭐⭐⭐⭐ |
| — | [Dirty Pipe](docs/bare-metal-lab.md) | CVE-2022-0847 kernel exploit | ⭐⭐⭐ |

Deploy and manage them with the launcher, and self-check flags:

```bash
cd labs
./lab_launcher.sh deploy all     # or: deploy 01
./check_flags.sh 'RUCR{...}'     # validate a captured flag
./tools/enumerate.sh             # run the privesc enumeration checklist
```

See the [lab catalog](labs/README.md) for the full workflow. Track flags on the
[scoreboard](labs/scoreboard/index.html), record your work in the
[student workbook](docs/workbook.md), run it as a competition with
[CTF mode](docs/ctf-mode.md), or spin up just the web lab with
[Docker](labs/06-web-exploitation/docker/README.md).

## Choose your track

| | Bare-metal / VM track | AWS cloud track |
|---|---|---|
| **Best for** | Individual study, a laptop, offline use | Cohorts, shared access, cloud/IaC practice |
| **You need** | A hypervisor (VMware/VirtualBox), the lab OVA | An AWS account, Terraform, AWS CLI |
| **Main attack** | Dirty Pipe privilege escalation | Recon & enumeration (optionally made vulnerable) |
| **Cost** | Free | AWS usage (destroy when done!) |
| **Full guide** | **[docs/bare-metal-lab.md](docs/bare-metal-lab.md)** | **[docs/aws-deployment.md](docs/aws-deployment.md)** |

## Repository map

```
.
├── README.md                         <- you are here
├── SECURITY.md                       <- safe-use rules & secret handling
├── docs/                             <- all learning material
│   ├── architecture.md               <- how the pieces fit together (diagrams)
│   ├── bare-metal-lab.md             <- VM track: build → exploit → detect → clean up
│   ├── cve-2022-0847-dirtypipe.md    <- deep dive on the vulnerability
│   ├── aws-deployment.md             <- cloud track: deploy, access, tear down
│   ├── instructor-guide.md           <- learning outcomes, flags, running a session
│   ├── ctf-mode.md                   <- run the range as a capture-the-flag event
│   ├── workbook.md                   <- printable student worksheet
│   ├── troubleshooting.md            <- common errors for both tracks
│   └── guides/                       <- instructional guides
│       ├── 00-getting-started.md         <- absolute-beginner primer
│       ├── linux-privesc-methodology.md  <- enumeration checklist
│       ├── web-app-testing.md            <- OWASP-style web method
│       ├── detection-and-logging.md      <- blue-team detection
│       └── glossary.md                   <- every term explained
│
├── labs/                             <- the hands-on labs
│   ├── README.md                     <- lab catalog + workflow
│   ├── lab_launcher.sh               <- deploy / list / reset labs
│   ├── check_flags.sh                <- self-service flag validator
│   ├── reset_labs.sh                 <- remove lab artifacts
│   ├── tools/enumerate.sh            <- privesc enumeration checklist script
│   ├── scoreboard/index.html         <- self-contained CTF scoreboard
│   ├── 01-suid-privesc/ … 05-path-hijack/   <- privesc labs (deploy.yml + guide + solution)
│   ├── 06-web-exploitation/          <- vulnerable web app (+ tools/, docker/)
│   ├── 07-detection-blueteam/        <- auditd detection lab (defensive)
│   ├── 08-writable-passwd/, 09-ld-preload/  <- more privesc labs
│   └── 10-binary-exploitation/       <- stack overflow / ret2win
│
├── Bare Metal Setup - Rutgers Cyber Range/
│   ├── main_debian.yml               <- provision target (Debian/Ubuntu)
│   ├── main_redhat.yml               <- provision target (RHEL/Fedora)
│   ├── users.txt                     <- lab accounts (one username per line)
│   ├── inventory.txt                 <- Ansible inventory (localhost)
│   ├── kernel_change_4.8.sh          <- build/boot a specific kernel
│   └── baremetal setup installer/
│       └── linux-installer.sh        <- installs Ansible on the target
│
└── cyberrange/hackbox-tf/            <- Terraform for the AWS cloud track
    ├── *.tf                          <- VPC, EC2, security groups, IAM, logging
    ├── modules/                      <- reusable Terraform modules
    ├── ec2_init/                     <- first-boot scripts (nginx, CloudWatch, kernel)
    ├── ansible_scripts/              <- user/group setup run on the instance
    └── web/                          <- the Nginx landing + error pages
```

## Quick start

### Fastest local start (Vagrant)

If you have Vagrant + VirtualBox, one command builds an isolated VM and deploys
every kernel-independent lab (01–10):

```bash
vagrant up          # build + provision
vagrant ssh         # then attack as 'vagrant' or 'su - student01' (pw: root)
```

### Bare-metal / VM track (summary)

1. Import the lab OVA into your hypervisor and boot it on an **isolated**
   (host-only or NAT) network. Log in as `exploit` / `exploit`.
   OVA download: <https://drive.google.com/drive/folders/1ANb-LaDyDZGe_ZivHizJ7Gqs2xRV9Dbk?usp=share_link>
2. Install Ansible and fetch this repo on the VM:
   ```bash
   cd "Bare Metal Setup - Rutgers Cyber Range/baremetal setup installer"
   chmod +x linux-installer.sh && ./linux-installer.sh
   ```
3. Provision the target:
   ```bash
   cd "Bare Metal Setup - Rutgers Cyber Range"
   ansible-playbook -i inventory.txt main_debian.yml      # or main_redhat.yml
   ```
4. Work the attack and defense steps in **[docs/bare-metal-lab.md](docs/bare-metal-lab.md)**.

### AWS cloud track (summary)

1. Install the AWS CLI and Terraform; run `aws configure`.
2. Edit `cyberrange/hackbox-tf/var.auto.tfvars` — at minimum set `admin_cidr`
   to your own IP (`/32`) and confirm the AMI matches your region.
3. Deploy:
   ```bash
   cd cyberrange/hackbox-tf
   terraform init
   terraform plan
   terraform apply
   ```
4. Connect via SSM or SSH, do the exercises, then **`terraform destroy`**.
   Full details: **[docs/aws-deployment.md](docs/aws-deployment.md)**.

## The exploit at a glance

Dirty Pipe (CVE-2022-0847) is a flaw in how the Linux kernel handled pipe page
buffers between versions **5.8 and 5.16.11 / 5.15.25 / 5.10.102**. It lets an
unprivileged local user overwrite data in files they can only *read*, which can
be turned into a full root compromise (for example by writing into `/etc/passwd`
or hijacking a `setuid` binary like `sudo`). The mechanism, the affected
versions, how the public exploits work, and how it was fixed are explained in
**[docs/cve-2022-0847-dirtypipe.md](docs/cve-2022-0847-dirtypipe.md)**.

## Cleaning up

- **VM track:** power off and delete the VM, or revert to a clean snapshot. The
  box is disposable — do not keep it around on a shared network.
- **AWS track:** `terraform destroy` from `cyberrange/hackbox-tf`. This removes
  the instance, VPC, Elastic IP, and key pair so you stop incurring cost and
  stop exposing a vulnerable host.

## Credits & history

This range was originally built for Rutgers coursework. The bare-metal Dirty
Pipe exercise uses the public exploit scanner by **Alexis Ahmed**
([CVE-2022-0847-DirtyPipe-Exploits](https://github.com/AlexisAhmed/CVE-2022-0847-DirtyPipe-Exploits)),
which itself is based on the original proof-of-concept by **Max Kellermann**,
who discovered and disclosed the vulnerability.
