# Lab 01 — SUID binary privilege escalation

**Difficulty:** ⭐ Beginner · **Works on:** any kernel · **Goal:** read the root-only flag

---

## Background

Every Linux file has permission bits. One special bit, **SUID** (`setuid`), makes
a program run with the privileges of its **owner** instead of the user who ran
it. When the owner is `root`, a SUID program runs as root for everyone — which
is fine for carefully written tools like `passwd`, but dangerous for programs
that can run arbitrary commands.

The project **[GTFOBins](https://gtfobins.github.io/)** catalogs ordinary
binaries that can be abused this way. `find` is a classic: it has an `-exec`
option, so a SUID-root `find` lets any user run commands as root.

## Your objective

An admin left a SUID-root copy of `find` on the system. Find it, abuse it to get
a root shell, and read the flag.

## Steps

1. **Log in as an unprivileged user** (e.g. `student01`, password `root`).

2. **Enumerate SUID binaries** — the single most useful privesc check:
   ```bash
   find / -perm -4000 -type f 2>/dev/null
   ```
   One result will be an unusual path under `/opt/lab/...`. That's your target.

3. **Confirm it:**
   ```bash
   ls -l /opt/lab/01-suid-privesc/find
   # -rwsr-xr-x  (the 's' is the SUID bit)
   ```

4. **Abuse it.** Think: how does `find` run a command? Check GTFOBins for `find`,
   or reason it out — `find` has `-exec`. You want a shell that *keeps* root
   privileges (`sh -p` does not drop them).

5. **Read the flag** at `/opt/lab/01-suid-privesc/flag.txt`, then validate it:
   ```bash
   ../check_flags.sh 'RUCR{...}'
   ```

## Think about it

- Why does `sh` need the `-p` flag here? (What does a normal shell do with
  elevated privileges on startup?)
- How would a defender *find* this weakness before an attacker does?
- Which SUID binaries on a real system are legitimate, and how would you tell?

Stuck? The full walkthrough is in [solution.md](solution.md).

## Remediation (the defensive lesson)

- Remove the SUID bit: `chmod u-s <file>`.
- Audit SUID binaries regularly (`find / -perm -4000 -type f`). Keep an allowlist
  of expected ones and alert on anything new.
- Never make shell-capable tools (`find`, `vim`, `awk`, `cp`, `bash`, …) SUID.
