# Security Policy &amp; Safe-Use Guide

This repository builds a **deliberately vulnerable** training environment. Please
read this page before deploying anything.

---

## 1. This range is intentionally insecure

The Rutgers Scarlet Castle Cyber Range exists so that students can practice
attacking and defending a realistic Linux host. To do that, it ships with
weaknesses **on purpose**, including:

- A Linux kernel that is vulnerable to **CVE-2022-0847 ("Dirty Pipe")**, a
  local privilege-escalation flaw.
- Local user accounts created with a weak, shared password.
- A web server and SSH exposed for reconnaissance exercises.
- A root-owned "flag" file that is only readable after a successful privilege
  escalation.

None of these are bugs in the lab. They are the lab. **Never reuse any
configuration, password, or key from this project on a real system.**

## 2. Isolation is mandatory

Because the range is vulnerable by design, it must be kept away from anything
you care about:

- **Preferred:** run the bare-metal/VM track on a host-only or NAT network with
  no inbound access from the internet or your campus/home LAN.
- **AWS track:** treat the account as disposable. Scope the security-group
  ingress to your own IP (see `admin_cidr` in
  `cyberrange/hackbox-tf/var.auto.tfvars`) rather than `0.0.0.0/0`, and
  **destroy the stack when you are done** (`terraform destroy`).
- Never join a range host to a domain, VPN, or shared credential store.
- Never store real data on it.

A vulnerable box reachable from the open internet will be compromised by
automated scanners, often within minutes, and can then be used to attack
others. That outcome is on the operator, not the lab.

## 3. Authorized use only

Everything here is for **authorized, educational** security practice: coursework,
CTF-style exercises, and personal study on infrastructure you own or have
written permission to test. Do not point these techniques at systems you do not
own or lack explicit authorization to assess.

## 4. Handling secrets in this repository

Terraform generates a real SSH private key and stores it in Terraform **state**.
State files and `*.pem` keys are now excluded by `.gitignore` and must never be
committed. If you fork or extend this project:

- Keep `terraform.tfstate*` and `*.pem` out of git (already enforced).
- Prefer a remote state backend (e.g. an encrypted S3 bucket with DynamoDB
  locking) over local state for anything shared.
- Rotate the generated key if it is ever exposed.

### Known historical exposure

Earlier commits in this repository's history contained
`terraform.tfstate.backup`, which included a generated RSA **private key** in
plaintext, along with AWS account identifiers. Those files have been removed
from the working tree and ignored going forward, but **git history still
contains them**. If that key was ever used against live infrastructure, treat
it as compromised:

1. Destroy or rebuild any EC2 instance that trusted that key
   (`terraform destroy`, then re-apply — Terraform will generate a fresh key).
2. Remove the old key pair from the AWS account.
3. If you need a clean history, purge the files with
   [`git filter-repo`](https://github.com/newren/git-filter-repo) or the BFG
   Repo-Cleaner and force-push (coordinate with collaborators first).

## 5. Reporting

This is a teaching project, not production software. If you find a problem that
affects users beyond the lab itself (for example, a secret accidentally
committed), open an issue describing **where** the problem is rather than
pasting the secret value, so it is not spread further.
