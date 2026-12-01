# Student Workbook

A printable worksheet to work through the range. Print it, or copy it into your
notes, and fill in each section as you go. Your instructor may collect it.

**Name:** ______________________  **Date:** ____________  **VM/stack:** ____________

---

## How to use this workbook

For every lab: **enumerate → exploit → capture → understand → defend.** Don't
just grab the flag — the "What I learned" and "Remediation" boxes are where the
real learning is recorded. Validate flags with `labs/check_flags.sh` or the
[scoreboard](../labs/scoreboard/index.html).

## Pre-lab checklist

- [ ] VM is on an **isolated** network (host-only/NAT), or a disposable AWS stack.
- [ ] I can log in as an unprivileged user and as root/sudo.
- [ ] Ansible is installed; labs deploy with `./lab_launcher.sh`.
- [ ] I read [Getting Started](guides/00-getting-started.md) and the
      [privesc methodology](guides/linux-privesc-methodology.md).

---

## Part A — Reconnaissance warm-up

Run `labs/tools/enumerate.sh` as an unprivileged user and answer:

1. Kernel version: ________________  In a known-vulnerable range? (y/n) ____
2. Unusual SUID binaries found: ________________________________________
3. `sudo -l` shows: ___________________________________________________
4. Root cron jobs / writable scripts: _________________________________
5. Files with capabilities: ___________________________________________
6. Writable PATH entries: _____________________________________________

---

## Part B — Privilege-escalation labs

For each lab, fill the box. (Commands you ran · flag · one thing you learned.)

### Lab 01 — SUID binary
- Enumeration command that found it: ____________________________________
- Exploit command: _____________________________________________________
- Flag captured? ☐   What I learned: ____________________________________
- Remediation: _________________________________________________________

### Lab 02 — Sudo misconfiguration
- Output of `sudo -l`: __________________________________________________
- Exploit command: _____________________________________________________
- Flag captured? ☐   What I learned: ____________________________________
- Remediation: _________________________________________________________

### Lab 03 — Cron privesc
- The vulnerable job + script: __________________________________________
- Payload I added: _____________________________________________________
- Flag captured? ☐   What I learned: ____________________________________
- Remediation: _________________________________________________________

### Lab 04 — Capabilities
- `getcap` finding: ____________________________________________________
- Exploit command: _____________________________________________________
- Flag captured? ☐   What I learned: ____________________________________
- Remediation: _________________________________________________________

### Lab 05 — PATH hijacking
- How I knew PATH was abusable: _________________________________________
- My malicious `id` + how I ran it: _____________________________________
- Flag captured? ☐   What I learned: ____________________________________
- Remediation: _________________________________________________________

### Lab 08 — Writable /etc/passwd
- How I generated the password hash: ____________________________________
- The line I added: ____________________________________________________
- Flag captured? ☐   What I learned: ____________________________________
- Remediation: _________________________________________________________

### Lab 09 — LD_PRELOAD via sudo
- The two things `sudo -l` revealed: ____________________________________
- My shared library's constructor did: _________________________________
- Flag captured? ☐   What I learned: ____________________________________
- Remediation: _________________________________________________________

---

## Part C — Web exploitation (Lab 06 / VulnBox)

### C1 — Command injection
- Payload: _____________________________________________________________
- What user am I now? __________  Flag: ________________________________

### C2 — Local File Inclusion
- Payload/URL: _________________________________________________________
- A sensitive file I could read: ______________  Flag: ________________

### C3 — SQL injection
- The query the app showed me: _________________________________________
- My UNION payload: ____________________________________________________
- Flag: ________________________________________________________________

### C4 — Reflected XSS
- Payload: _____________________________________________________________
- What an attacker could do with this: _________________________________

**Chaining:** Could you use C1 (command injection) + a Part B technique to go
from web to root? Describe the chain: _________________________________________

---

## Part D2 — Binary exploitation (Lab 10)

- `win()` address (from `nm`/`objdump`): ______________________________
- Offset to the saved return address: ________  How I found it: ________
- Did you need a stack-alignment (`ret`) gadget? Why? __________________
- Flag captured? ☐   One compiler protection that would have stopped it: ______

---

## Part D — The real CVE (Dirty Pipe)

- Kernel version and why it's vulnerable: ______________________________
- `exploit-1` result (`whoami`): _________  `exploit-2` target: __________
- In your own words, how does Dirty Pipe work? (2–3 sentences)
  ______________________________________________________________________
  ______________________________________________________________________

---

## Part E — Defense (Lab 07 / blue team)

Deploy Lab 07, re-run two attacks of your choice, and record detections.

| Attack | auditd key that fired | User | Timestamp |
|--------|----------------------|------|-----------|
|        |                      |      |           |
|        |                      |      |           |

- One new detection rule I wrote: ______________________________________
- Which attack was hardest to detect, and why? _________________________

---

## Part F — Reflection

1. Which single misconfiguration surprised you most as "instant root"? Why?
2. If you administered this box, what **three** changes would remove the most
   risk?
3. Which attacks would a **network** sensor never see, and what does that imply
   about where you must collect telemetry?

**Score:** flags captured ____ / 13   ·   points ____ / 2400
