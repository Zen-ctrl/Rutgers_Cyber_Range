# Lab 02 — Sudo misconfiguration

**Difficulty:** ⭐ Beginner · **Works on:** any kernel · **Goal:** read the root-only flag

---

## Background

`sudo` lets administrators grant specific users the right to run specific
commands as root. The danger is granting a command that can **run other
commands**. Text editors (`vim`), pagers (`less`), and scripting tools (`awk`,
`perl`, `python`) can all spawn a shell — so `NOPASSWD: /usr/bin/awk` is really
"passwordless root."

The first thing to run after landing on a host is:

```bash
sudo -l
```

It lists exactly what the current user may run with sudo. Attackers check it
immediately; so should defenders when auditing.

## Your objective

Log in as `student01` (password `root`), discover the sudo grant, and abuse it
to read `/opt/lab/02-sudo-misconfig/flag.txt`.

## Steps

1. `sudo -l` — read what you're allowed to run as root.
2. Recognize that the allowed binary can execute arbitrary commands. Look it up
   on [GTFOBins](https://gtfobins.github.io/) under the **Sudo** section, or
   reason about how that tool runs code.
3. Spawn a root shell (or directly run a command as root).
4. Read the flag and verify it with `../check_flags.sh`.

## Think about it

- `sudo -l` showed one binary. How many *other* GTFOBins entries would have been
  just as exploitable (`vim`, `less`, `find`, `env`, `python`)?
- If the admin really only needed one awk one-liner, how could they have granted
  it safely? (Hint: a fixed script with no user-controlled input.)

Full walkthrough: [solution.md](solution.md).

## Remediation

- Grant sudo to **specific, non-interactive** commands with fixed arguments, and
  prefer a dedicated wrapper script you control over a general-purpose
  interpreter.
- Review `/etc/sudoers` and `/etc/sudoers.d/*` regularly; treat any
  interpreter/editor/pager grant as equivalent to full root.
