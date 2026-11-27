# Lab 03 — Cron privilege escalation

**Difficulty:** ⭐⭐ Easy · **Works on:** any kernel · **Goal:** read the root-only flag

---

## Background

`cron` runs scheduled jobs. System jobs live in `/etc/crontab` and
`/etc/cron.d/*` and specify **which user** each job runs as — often `root`. If a
root cron job executes a script that a normal user can **write to**, that user
controls what root runs. It's one of the most common real-world Linux privesc
paths because "backup" and "cleanup" scripts are so often left world-writable.

## Your objective

A root cron job runs a script every minute. Find it, notice you can edit it, make
it escalate your privileges, and read `/opt/lab/03-cron-privesc/flag.txt`.

## Steps

1. **Enumerate scheduled jobs:**
   ```bash
   cat /etc/crontab; ls -la /etc/cron.d/; cat /etc/cron.d/*
   ```
   Identify a job that runs **as root**, and note the script it calls.

2. **Check the script's permissions:**
   ```bash
   ls -l /opt/lab/03-cron-privesc/backup.sh
   ```
   If you can write to it (look for `w` for others, or ownership you control),
   you win.

3. **Plant a privilege-escalation payload** inside the script. A common trick is
   to have root make you a copy of a shell with the SUID bit set, which you can
   then run to become root yourself. (Think about what command, running as root,
   would give *you* lasting root access.)

4. **Wait up to 60 seconds** for cron to run, then use your payload and read the
   flag. Validate with `../check_flags.sh`.

## Think about it

- The job runs every minute. How would an attacker make this stealthier (clean
  up after themselves)?
- Why is a world-writable script owned by root so much worse than a
  world-writable file owned by a normal user?

Full walkthrough: [solution.md](solution.md).

## Remediation

- Scripts run by root cron jobs must be owned by root and **not** writable by
  others (`chmod 755`, `chown root:root`).
- Store such scripts outside user-writable locations.
- Audit `/etc/cron.d`, `/etc/crontab`, and the directory permissions of every
  path a root job touches.
