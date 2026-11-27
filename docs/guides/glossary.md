# Glossary

Plain-language definitions of terms used throughout the range. If something in a
lab is unfamiliar, look it up here.

---

**AMI (Amazon Machine Image)** — a template AWS uses to launch an EC2 instance.
Region-specific.

**Ansible** — an automation tool that configures machines by running "playbooks"
(YAML files of tasks). The range uses it to build the labs.

**auditd** — the Linux audit daemon; records security-relevant events (syscalls,
file changes) for detection.

**Capabilities (Linux)** — fine-grained slices of root's power (e.g.
`cap_setuid` = change user ID) that can be granted to individual binaries
instead of full setuid-root.

**CloudWatch** — AWS's monitoring/logging service; the cloud track streams host
logs to it.

**Command injection** — a vulnerability where user input reaches a shell command
unsanitized, letting an attacker run arbitrary OS commands (CWE-78).

**CVE (Common Vulnerabilities and Exposures)** — a public identifier for a
specific known vulnerability, e.g. CVE-2022-0847 (Dirty Pipe).

**CTF (Capture The Flag)** — a competition format where you solve security
challenges to retrieve "flags" (secret strings).

**Dirty Pipe** — CVE-2022-0847, a Linux kernel (5.8–5.16) flaw allowing an
unprivileged user to overwrite read-only files and escalate to root. See the
[deep dive](../cve-2022-0847-dirtypipe.md).

**EC2 (Elastic Compute Cloud)** — AWS virtual servers.

**Elastic IP** — a static public IP you attach to an EC2 instance.

**Enumeration** — the methodical gathering of information about a target (users,
services, permissions) that precedes exploitation.

**Flag** — a secret string proving you completed a challenge. This range uses the
format `RUCR{...}`.

**Foothold** — initial, usually low-privilege, access to a system (e.g. a shell
as `www-data`), from which you escalate.

**GTFOBins** — a catalog (gtfobins.github.io) of standard Unix binaries that can
be abused to escalate privileges or break out of restricted environments.

**Hypervisor** — software that runs virtual machines (VirtualBox, VMware).

**IAM (Identity and Access Management)** — AWS's permissions system; the range's
EC2 role is scoped to only SSM + CloudWatch.

**iptables** — the classic Linux firewall configuration tool.

**LFI (Local File Inclusion)** — a web flaw where a user-controlled path is
included/read by the server, exposing files it shouldn't (CWE-98). Related:
**path traversal** (CWE-22).

**Least privilege** — the principle that every user/process should have only the
access it needs. Most privesc labs exist because this was violated.

**OVA** — a packaged virtual-machine image you import into a hypervisor.

**OWASP** — the Open Worldwide Application Security Project; publishes the Top 10
web risks and testing guides.

**Page cache** — the kernel's in-memory cache of file contents; central to how
Dirty Pipe works.

**PATH** — the list of directories the shell searches for commands. Hijacking it
can trick privileged programs into running attacker code (Lab 05).

**Pipe** — a kernel channel passing data between processes (`cmd1 | cmd2`).

**Playbook** — an Ansible YAML file describing tasks to run on a host.

**Privilege escalation (privesc)** — going from limited access to higher
privileges, typically to `root`.

**Reverse shell** — a shell an attacker receives by making the target connect
*out* to the attacker, bypassing inbound firewall rules.

**root** — the all-powerful superuser account on Unix/Linux (UID 0).

**setuid / SUID** — a permission bit making a program run as its owner rather
than the user who launched it. Dangerous on shell-capable binaries (Lab 01).

**SSM Session Manager** — an AWS service for shell access to EC2 without opening
SSH ports.

**sudo** — runs a command as another user (usually root) under controlled rules
in `/etc/sudoers`. Misconfigured rules are a common privesc path (Lab 02).

**Terraform** — an infrastructure-as-code tool; builds the AWS environment from
`.tf` files.

**VPC (Virtual Private Cloud)** — an isolated virtual network in AWS.

**www-data** — the default unprivileged user the web server runs as on
Debian/Ubuntu; a web exploit usually lands you here first.
