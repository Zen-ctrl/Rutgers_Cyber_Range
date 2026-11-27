# Detection &amp; logging (the blue-team guide)

Attacking is only half the range. Defenders need to **see** attacks in the
evidence they leave behind. This guide shows where the footprints are for each
lab and how to build detections — the skill that turns "someone got root" into
"we caught it at 02:14 and here's the timeline."

---

## The logs that matter on Linux

| Log | Debian/Ubuntu path | RHEL path | What it captures |
|---|---|---|---|
| Authentication | `/var/log/auth.log` | `/var/log/secure` | logins, `sudo`, `su`, SSH |
| System messages | `/var/log/syslog` | `/var/log/messages` | general daemon activity |
| Kernel | `/var/log/kern.log`, `dmesg` | `/var/log/dmesg` | kernel events |
| Web server | `/var/log/nginx/*`, `/var/log/apache2/*` | same | requests, errors |
| Audit (if enabled) | `/var/log/audit/audit.log` | same | syscalls via `auditd` |

On the AWS track these are shipped to **CloudWatch Logs** (see
`cyberrange/hackbox-tf/ec2_init/aws_logs.json`), so you can practice detection
from centralized logs.

## Build a detection habit: auditd

`auditd` is the most powerful built-in tool for catching privilege escalation.

```bash
sudo apt install -y auditd
# Watch sensitive files and privilege-changing syscalls:
sudo auditctl -w /etc/passwd -p wa -k passwd_changes
sudo auditctl -w /etc/sudoers -p wa -k sudoers_changes
sudo auditctl -w /etc/sudoers.d -p wa -k sudoers_changes
sudo auditctl -a always,exit -F arch=b64 -S execve -k exec
sudo auditctl -a always,exit -F arch=b64 -S setuid -F a0=0 -k setuid_root
# Review:
sudo ausearch -k setuid_root -i | tail
```

## Per-lab detection

### Lab 01 — SUID abuse
- **Signal:** a new SUID-root binary appears; it spawns a shell.
- **Detect:** baseline SUID files (`find / -perm -4000 -type f`) and diff on a
  schedule; `auditd` `execve` shows `.../find` launching `/bin/sh`.

### Lab 02 — sudo misconfiguration
- **Signal:** `sudo` used to run an interpreter that then spawns a shell.
- **Detect:** `/var/log/auth.log` logs every `sudo` command and user; alert on
  sudo of `awk`/`vim`/`less`/`env`/`python`.

### Lab 03 — cron privesc
- **Signal:** a root cron job writes a SUID binary / modifies files unexpectedly.
- **Detect:** file-integrity monitoring on the cron script; `auditd` on `chmod`
  with the setuid bit and on writes to `/tmp`.

### Lab 04 — capabilities
- **Signal:** a binary with `cap_setuid` calls `setuid(0)`.
- **Detect:** baseline `getcap -r /` and diff; `auditd` `setuid` syscall with
  `a0=0` (setting UID to root).

### Lab 05 — PATH hijack
- **Signal:** a setuid program executes a binary from a user-writable dir
  (`/tmp`, a home directory).
- **Detect:** `auditd` `execve` showing a privileged process running a program
  from an unusual path.

### Lab 08 — writable /etc/passwd
- **Signal:** a new UID-0 account appears; `/etc/passwd` is written by a
  non-admin.
- **Detect:** `auditd -w /etc/passwd -p wa`; alert on more than one UID-0 account
  (`awk -F: '$3==0' /etc/passwd`); file-integrity monitoring.

### Lab 09 — LD_PRELOAD via sudo
- **Signal:** a `sudo` invocation carrying `LD_PRELOAD`; a sudo'd command spawns
  an unexpected shell.
- **Detect:** `/var/log/auth.log` logs the sudo command and environment; alert on
  sudo events where `LD_PRELOAD`/`LD_*` is set; `auditd` `execve` showing the
  sudo'd binary spawning `/bin/bash`.

### Lab 06 — web exploitation
- **Signal:** web requests with shell metacharacters or traversal sequences.
- **Detect:** grep the access log:
  ```bash
  grep -E '%3B|;|\.\./|/etc/passwd|cat\+|%20cat' /var/log/apache2/access.log
  ```
  Alert on `www-data` spawning shells (`auditd` `execve` with the web user).

### Dirty Pipe (bare-metal)
- **Signal:** `/etc/passwd` changes; an unprivileged user becomes root with no
  `sudo`/`su` in the logs (that absence is itself a clue — it's a *local kernel*
  exploit, invisible to network sensors).
- **Detect:** file-integrity monitoring on `/etc/passwd`; `auditd` on writes to
  it and on `setuid` binaries being overwritten.

## Exercise: build a timeline

After completing any lab, reconstruct what happened using only the logs:

1. What was the earliest suspicious event, and when?
2. What account was involved, and how did it gain privileges?
3. What would have *alerted* you in real time?
4. Write a 5-line incident summary (who/what/when/how/impact).

## Defensive principles the labs reinforce

- **Least privilege:** most labs exist because something had more power than it
  needed (SUID, sudo, capabilities).
- **Integrity monitoring:** silent changes (`/etc/passwd`, cron scripts) are
  caught by baselining + alerting, not by watching logs scroll.
- **Centralize logs:** an attacker who gets root can wipe local logs; shipping
  them off-host (CloudWatch, a SIEM) preserves evidence.
- **Patch:** kernel exploits like Dirty Pipe have exactly one real fix.
