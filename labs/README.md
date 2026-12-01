# Scarlet Castle Cyber Range — Lab Catalog

A set of self-contained, hands-on labs. Most are **kernel-independent**, so they
work on any Linux VM (unlike the Dirty Pipe exercise, which needs a specific
kernel). Each lab plants a **flag** you can only capture by completing it, and a
self-check script tells you if you got it right — without spoiling the answers.

> ⚠️ Every lab deliberately weakens the host. Run only on an **isolated VM**.
> See [../SECURITY.md](../SECURITY.md).

---

## Prerequisites

- Run the labs **on the target VM** (not a control node), as `root`/`sudo` to
  deploy and as an **unprivileged user** to attack.
- Any non-root account works for the attack side. The OVA's `exploit` user is
  fine; `main_debian.yml` and Lab 02 also create `student01`–`student03`
  (password `root`).
- `ansible` must be installed (see `../Bare Metal Setup - Rutgers Cyber Range/baremetal setup installer/linux-installer.sh`).

## How the labs work

Each lab lives in `labs/<id>/` and contains:

| File | What it is |
|---|---|
| `deploy.yml` | An Ansible playbook that creates the vulnerability and plants the flag. |
| `guide.md` | The student-facing brief: background, objective, hints, remediation. |
| `solution.md` | The full walkthrough (spoilers). |

Deploy and manage labs with the launcher (run on the target VM):

```bash
cd labs
./lab_launcher.sh            # interactive menu
./lab_launcher.sh list       # list labs
./lab_launcher.sh deploy 01  # deploy one lab (prefix match)
./lab_launcher.sh deploy all # deploy everything
./lab_launcher.sh reset      # remove lab artifacts
```

Or run a single lab directly:

```bash
sudo ansible-playbook labs/01-suid-privesc/deploy.yml
```

Check a captured flag (no plaintext answers are stored in the script):

```bash
cd labs
./check_flags.sh 'RUCR{...}'
./check_flags.sh --progress
```

## Helper tools

- **`tools/enumerate.sh`** — a small, readable local-enumeration script that runs
  the [privesc methodology](../docs/guides/linux-privesc-methodology.md) checklist
  (SUID, sudo, cron, capabilities, PATH, writable files) and prints what it
  finds. Run it as the unprivileged user you're escalating from.
- **`06-web-exploitation/tools/revshell.sh`** — starts a listener and prints
  reverse-shell payloads to turn the web command-injection into an interactive
  shell (isolated lab use only).
- **`scoreboard/index.html`** — a self-contained CTF scoreboard. Open it in a
  browser, paste flags, and watch your score; progress is saved in the browser
  and no answers are stored in the page.

## The labs

| # | Lab | Technique | Difficulty | Kernel-dependent? |
|---|-----|-----------|:---:|:---:|
| 01 | [SUID binary privesc](01-suid-privesc/guide.md) | GTFOBins / setuid abuse | ⭐ | no |
| 02 | [Sudo misconfiguration](02-sudo-misconfig/guide.md) | `sudo -l`, shell escapes | ⭐ | no |
| 03 | [Cron privesc](03-cron-privesc/guide.md) | world-writable root cron script | ⭐⭐ | no |
| 04 | [Capabilities privesc](04-capabilities-privesc/guide.md) | `cap_setuid` on an interpreter | ⭐⭐ | no |
| 05 | [PATH hijacking](05-path-hijack/guide.md) | relative command + `$PATH` | ⭐⭐⭐ | no |
| 06 | [Web exploitation (VulnBox)](06-web-exploitation/guide.md) | cmd injection, LFI, SQLi, XSS | ⭐⭐⭐ | no |
| 07 | [Detection / blue team](07-detection-blueteam/guide.md) | auditd — *detect* the attacks | ⭐⭐⭐ | no |
| 08 | [Writable /etc/passwd](08-writable-passwd/guide.md) | add a UID-0 account | ⭐⭐ | no |
| 09 | [LD_PRELOAD via sudo](09-ld-preload/guide.md) | `env_keep` + shared library | ⭐⭐⭐ | no |
| 10 | [Binary exploitation (ret2win)](10-binary-exploitation/guide.md) | stack buffer overflow | ⭐⭐⭐⭐ | no |
| — | [Dirty Pipe (bare-metal)](../docs/bare-metal-lab.md) | CVE-2022-0847 kernel exploit | ⭐⭐⭐ | **yes (5.8–5.16)** |

Lab 07 is **defensive** (no capture flag — you detect the others). Lab 06 can
also be run standalone in [Docker](06-web-exploitation/docker/README.md).

## Suggested learning path

1. **Enumerate first.** Read [Linux privesc methodology](../docs/guides/linux-privesc-methodology.md)
   and practice the checklist on a freshly deployed box.
2. **Local privesc fundamentals:** labs 01 → 02 → 03 → 04 → 05, then 08 and 09
   (each teaches one misconfiguration class).
3. **Web to root:** lab 06 — get a foothold via the web app (command injection,
   LFI, SQLi, XSS), then re-use your privesc skills to reach root.
4. **The real CVE:** the [Dirty Pipe bare-metal lab](../docs/bare-metal-lab.md).
5. **Defense:** lab 07 (blue team) — detect everything you just did with
   auditd — plus the "Detection"/"Fix" section of every lab and the
   [detection & logging guide](../docs/guides/detection-and-logging.md).

Track your flags on the [scoreboard](scoreboard/index.html) and record your work
in the [student workbook](../docs/workbook.md).

New to all this? Start with [Getting started](../docs/guides/00-getting-started.md).
Want a competition format? See [CTF mode](../docs/ctf-mode.md).
