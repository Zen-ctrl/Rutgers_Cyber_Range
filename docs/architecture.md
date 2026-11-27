# Architecture

This page explains how the range is put together so you understand *what* you
are attacking and *why* each component exists. There are two deployment shapes —
a local VM and an AWS stack — that share the same learning goals.

---

## Bare-metal / VM track

A single Linux VM plays every role. You run everything on it directly.

```
              Your hypervisor (VMware / VirtualBox)
   ┌──────────────────────────────────────────────────────┐
   │   Lab VM  (Ubuntu 20.04, vulnerable kernel >= 5.8)     │
   │                                                        │
   │   login: exploit / exploit                             │
   │                                                        │
   │   ┌────────────┐   ┌───────────────┐  ┌────────────┐  │
   │   │ Apache+PHP │   │ lab users      │  │ root-only  │  │
   │   │ (recon     │   │ student01..03  │  │ flag file  │  │
   │   │  target)   │   │ (weak passwd)  │  │ /var/www/  │  │
   │   └────────────┘   └───────────────┘  │ restricted │  │
   │                                        │ .txt       │  │
   │   ┌───────────────────────────────┐    └────────────┘  │
   │   │ Dirty Pipe exploit (compiled) │  reads flag ───────┘
   │   │ CVE-2022-0847                 │  after escalation
   │   └───────────────────────────────┘                    │
   └──────────────────────────────────────────────────────┘
        host-only / NAT network — NO inbound from internet
```

**Who builds what:**

- The **OVA** ships the base OS, the `exploit` login, and the Dirty Pipe
  exploit source already present.
- The **Ansible playbook** (`main_debian.yml` or `main_redhat.yml`) adds the
  web server, the low-privilege lab accounts, and the root-only flag.
- **You**, as a lab user, compile and run the exploit to become root and read
  the flag — then switch hats and find your own tracks in the logs.

## AWS cloud track

Terraform provisions a small, self-contained environment in one region. It is
built from reusable modules so the same code can scale or be reused.

```
AWS Region (us-east-1 by default)
┌───────────────────────────────────────────────────────────────┐
│  VPC  10.10.0.0/16                                              │
│                                                                 │
│   Internet Gateway                                              │
│        │                                                        │
│        │        Public subnet 10.10.0.0/24                      │
│   ┌────┴─────────────────────────────────────────────┐         │
│   │                                                    │        │
│   │   ┌──────────────────────────────┐   Elastic IP   │        │
│   │   │  EC2 target (Ubuntu)          │◄── (static) ───┼── you  │
│   │   │  - Nginx + lab web pages      │                │   via  │
│   │   │  - lab users (Ansible)        │                │ SSH /  │
│   │   │  - CloudWatch agent           │                │  SSM   │
│   │   └───────────────┬───────────────┘                │        │
│   └───────────────────┼────────────────────────────────┘        │
│                       │                                          │
│   Security group: 80/443 open to all, 22 limited to admin_cidr   │
│                       │                                          │
│            ┌──────────▼──────────┐    ┌────────────────────┐    │
│            │ CloudWatch Logs      │    │ IAM instance role   │    │
│            │ (auth, syslog, kern, │    │ (SSM + CloudWatch   │    │
│            │  nginx access/error) │    │  permissions only)  │    │
│            └──────────────────────┘    └────────────────────┘    │
└───────────────────────────────────────────────────────────────┘
```

### Terraform layout

| File / module | Responsibility |
|---|---|
| `providers.tf`, `main.tf` | AWS provider and shared data sources (account, region). |
| `variables.tf`, `var.auto.tfvars` | Inputs: region, CIDRs, AMI, instance size, `admin_cidr`. |
| `vpc.tf` + `modules/vpc` | VPC, public subnet, internet gateway, routing. |
| `sg.tf` + `modules/sg` | Security group and its ingress/egress rules. |
| `ec2.tf` + `modules/ec2` | The EC2 instance, Elastic IP, and all first-boot provisioning. |
| `iam.tf` | Instance role granting **only** SSM + CloudWatch access (no broad permissions). |
| `cloudwatch.tf` + `modules/cloudwatch` | Log group that receives the streamed logs. |
| `ssh-key.tf` | Generates an RSA key pair and registers it with AWS. |
| `ec2_init/` | Scripts run on first boot: `init.sh` (packages), `nginx.conf`, `aws_logs.json` (CloudWatch config), `kernal-upgrade.sh` (optional vulnerable kernel). |
| `ansible_scripts/` | Playbooks run on the instance to create users/groups. |
| `web/` | The Nginx landing page and error page. |

### How the instance is provisioned

Terraform uses `null_resource` provisioners (over SSH) in a deliberate order so
the box is configured right after it boots:

1. `ssh-init` runs `ec2_init/init.sh` — installs Nginx, Ansible, and the
   CloudWatch agent, and prepares upload directories.
2. `provision_files` uploads the web pages, the Ansible scripts, the Nginx
   config, and the CloudWatch config.
3. `custom-configs` moves the configs into place, restarts Nginx, runs the
   Ansible playbooks to create the lab users, and starts the CloudWatch agent.

Each provisioner is "triggered" by a hash of its source files, so re-running
`terraform apply` only re-provisions when something actually changed.

## Security boundaries (and intentional gaps)

Understanding the boundaries is part of the lesson:

- **IAM least privilege** — the instance role (`iam.tf`) can talk to SSM and
  push logs to CloudWatch, and nothing else. This is good practice worth
  imitating.
- **SSH exposure** — `admin_cidr` restricts port 22. The default of
  `0.0.0.0/0` is intentionally called out as *wrong* so you learn to scope it.
- **Web exposure** — ports 80/443 are open to the world because recon is part
  of the lab. On a real system you would restrict these too.
- **The kernel** — the cloud instance runs a current AMI and is **not**
  Dirty-Pipe-vulnerable by default. `ec2_init/kernal-upgrade.sh` can install a
  5.8 kernel to make it vulnerable; do this only on a properly isolated stack.
  See [aws-deployment.md](aws-deployment.md).

## Where to go next

- Attack walkthrough: [bare-metal-lab.md](bare-metal-lab.md)
- The vulnerability itself: [cve-2022-0847-dirtypipe.md](cve-2022-0847-dirtypipe.md)
- Cloud deploy/teardown: [aws-deployment.md](aws-deployment.md)
