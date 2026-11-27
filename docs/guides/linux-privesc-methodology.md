# Linux privilege-escalation methodology

A repeatable checklist for going from an unprivileged shell to root. This is the
single most useful skill the range teaches: **privilege escalation is mostly
enumeration.** You rarely need an exotic exploit — you need to look carefully and
recognize a misconfiguration.

Use this guide alongside every lab. Labs 01–05 each correspond to one section
below.

---

## 0. Orient yourself

```bash
id                     # your UID/GID and groups
whoami
hostname; uname -a     # OS and kernel (kernel version matters for CVEs)
cat /etc/os-release
ip a; ss -tlnp         # network interfaces and listening services
```

Write down: who you are, the kernel version, what's listening.

## 1. Kernel exploits

If the kernel is old/unpatched, a public exploit may give instant root.

```bash
uname -r
```
Compare against known CVEs (e.g. **Dirty Pipe** affects 5.8–5.16.11/5.15.25/5.10.102).
This is the [bare-metal Dirty Pipe lab](../bare-metal-lab.md). Kernel exploits
are powerful but noisy and version-specific — check misconfigurations too.

## 2. SUID / SGID binaries  → Lab 01

```bash
find / -perm -4000 -type f 2>/dev/null     # SUID
find / -perm -2000 -type f 2>/dev/null     # SGID
```
Anything unusual (not a standard system binary) is a lead. Cross-reference with
[GTFOBins](https://gtfobins.github.io/): if a SUID binary appears there, it can
likely be abused.

## 3. Sudo rights  → Lab 02

```bash
sudo -l                 # what can you run as root?
```
Any interpreter, editor, or pager (`awk`, `perl`, `python`, `vim`, `less`,
`find`, `env`, ...) granted via sudo is usually full root. Check GTFOBins' "Sudo"
section.

## 4. Scheduled jobs (cron)  → Lab 03

```bash
cat /etc/crontab; ls -la /etc/cron.*; cat /etc/cron.d/* 2>/dev/null
crontab -l 2>/dev/null
```
Look for jobs running **as root** that execute a script you can write to, or that
live in a directory you can write to. Check the permissions of every referenced
path.

## 5. Capabilities  → Lab 04

```bash
getcap -r / 2>/dev/null
```
Capabilities like `cap_setuid`, `cap_dac_override`, or `cap_dac_read_search` on
the wrong binary (especially interpreters) are a direct path to root.

## 6. Writable files & PATH  → Lab 05

```bash
# World-writable files and directories
find / -writable -type f 2>/dev/null | grep -vE '^/proc|^/sys'
find / -perm -2 -type d 2>/dev/null
# Is your PATH safe? (a '.' or writable dir early in PATH is dangerous)
echo "$PATH"
```
Watch for privileged programs that call other commands by **relative** name — you
may be able to hijack them through `$PATH`.

## 7. Credentials & information lying around

```bash
# Readable config/backups/history that may hold secrets
ls -la /var/backups /opt /srv 2>/dev/null
grep -RiaE 'password|secret|api[_-]?key' /var/www /etc 2>/dev/null | head
cat ~/.bash_history 2>/dev/null
find / -name 'id_rsa' -o -name '*.pem' 2>/dev/null
```
Reused passwords and leaked keys are a top real-world escalation path.

## 8. Running services & internals

```bash
ps aux --forest
ss -tlnp
```
A service running as root on localhost may be exploitable from your foothold.

---

## Automate (but understand first)

Tools like **LinPEAS** and **linux-smart-enumeration (lse.sh)** automate this
checklist. Learn the manual steps first — on an exam, an interview, or a locked-
down target, you need to know *why* each check matters, not just read a tool's
output.

## From this list to the labs

| Enumeration finding | Exploit it in |
|---|---|
| Unusual SUID binary | [Lab 01](../../labs/01-suid-privesc/guide.md) |
| Dangerous `sudo -l` entry | [Lab 02](../../labs/02-sudo-misconfig/guide.md) |
| Writable root cron script | [Lab 03](../../labs/03-cron-privesc/guide.md) |
| `cap_setuid` on an interpreter | [Lab 04](../../labs/04-capabilities-privesc/guide.md) |
| Relative command in a SUID program | [Lab 05](../../labs/05-path-hijack/guide.md) |
| Writable `/etc/passwd` | [Lab 08](../../labs/08-writable-passwd/guide.md) |
| `LD_PRELOAD` kept across sudo | [Lab 09](../../labs/09-ld-preload/guide.md) |
| Old kernel | [Dirty Pipe lab](../bare-metal-lab.md) |

Then flip to defense: [detection & logging](detection-and-logging.md).
