# Lab 07 — Detection (blue team)

**Difficulty:** ⭐⭐⭐ Medium · **Works on:** any kernel · **Goal:** *detect* the other labs (no capture flag — this is defensive)

---

## Background

Attacking teaches you what to look for; defending is where that pays off. This
lab installs **auditd** (the Linux Audit daemon) with a ruleset targeting the
exact techniques the offensive labs use, then asks you to hunt for the evidence.

auditd records security-relevant kernel events — file changes, privilege
changes, program executions — tagged with a **key** so you can search them:

```bash
ausearch -k <key> -i          # -i makes IDs human-readable
```

## Setup

```bash
cd labs
./lab_launcher.sh deploy 07          # installs auditd + the RUCR ruleset
sudo auditctl -l                     # confirm rules are loaded
```

The ruleset ([audit.rules](audit.rules)) defines these keys:

| Key | Catches |
|---|---|
| `rucr_passwd` / `rucr_shadow` / `rucr_group` | writes to auth files (Lab 08) |
| `rucr_sudoers` | sudoers tampering (Labs 02, 09) |
| `rucr_cron` | cron tampering (Lab 03) |
| `rucr_setuid_root` | a process setting UID to 0 (Labs 01, 04, 05, 09) |
| `rucr_chmod` | setting file modes / the setuid bit (Labs 01, 03) |
| `rucr_exec` | every program execution (follow the attacker) |

## Tasks

Work through these as graded deliverables.

### Task 1 — Attack, then detect
For **each** offensive lab you've deployed:
1. Run the exploit from its solution (as the unprivileged user).
2. In a root shell, find the event(s) with the matching key, e.g.:
   ```bash
   sudo ausearch -k rucr_setuid_root -i | tail
   sudo ausearch -k rucr_passwd -i | tail
   sudo ausearch -k rucr_sudoers -i | tail
   ```
3. Record: which key fired, the user, the process, and the timestamp.

### Task 2 — Build an incident timeline
Using only the audit log (and `/var/log/auth.log`), reconstruct the attack for
one lab as a timeline: first suspicious event → escalation → root action.
`aureport` helps:
```bash
sudo aureport -x --summary        # executables summary
sudo aureport -au                 # authentication events
```

### Task 3 — Write a new detection
The provided rules are broad. Write **one** sharper rule of your own — for
example, alert when a process in a user's home directory or `/tmp` is executed by
a privileged process (the PATH-hijack and cron labs do this). Add it to
`/etc/audit/rules.d/` and prove it fires.

### Task 4 — Reduce the noise
`rucr_exec` logs *everything*. Propose how you'd keep the signal (attacker
commands) while cutting routine noise — e.g. filtering by UID transitions, or
watching only specific directories. Explain the trade-off.

## Discussion

- Which attacks were **loud** (many events) and which were **quiet**? Why?
- Dirty Pipe produces almost no auth-log evidence. What *did* give it away?
- An attacker who reaches root can wipe `/var/log` and even local audit logs.
  How does shipping audit events off-host (to the AWS track's CloudWatch, or a
  SIEM) change the game?

See [solution.md](solution.md) for example queries and expected events, and the
[detection & logging guide](../../docs/guides/detection-and-logging.md) for the
per-lab breakdown.
