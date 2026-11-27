# Instructor guide

Notes for running the Scarlet Castle Cyber Range as a teaching exercise:
learning outcomes, a suggested session flow, the flag values, grading ideas, and
how to reset between cohorts.

---

## The lab suite at a glance

Beyond the flagship Dirty Pipe exercise, the range includes nine self-contained
labs (see the [lab catalog](../labs/README.md)), all **kernel-independent**, so
they run on any Linux VM — handy when students' VMs don't all have a vulnerable
kernel:

- Privilege escalation: 01 SUID abuse · 02 sudo misconfig · 03 cron ·
  04 capabilities · 05 PATH hijack · 08 writable /etc/passwd · 09 LD_PRELOAD.
- Web: 06 VulnBox (command injection, LFI, SQL injection, reflected XSS) — also
  runnable standalone via [Docker](../labs/06-web-exploitation/docker/README.md).
- Defense: 07 blue-team detection with auditd — students *catch* the attacks.

Students can track flags on the [scoreboard](../labs/scoreboard/index.html) and
record their work in the printable [workbook](workbook.md).

Deploy everything with `cd labs && ./lab_launcher.sh deploy all`, reset with
`./lab_launcher.sh reset`, and have students self-verify flags with
`./check_flags.sh`. To run the whole thing as a competition, see
[CTF mode](ctf-mode.md), which includes a points board and a blue-team scoring
scheme. The supporting guides —
[getting started](guides/00-getting-started.md),
[privesc methodology](guides/linux-privesc-methodology.md),
[web testing](guides/web-app-testing.md),
[detection & logging](guides/detection-and-logging.md), and the
[glossary](guides/glossary.md) — make good pre-reading and lecture material.

---

## Learning outcomes

Students who complete the range should be able to:

| # | Outcome | Assessed by |
|---|---|---|
| 1 | Identify services and open ports on an unknown Linux host | Recon notes (Part 3 of the lab) |
| 2 | Determine whether a kernel is affected by a given CVE | `uname -r` + version comparison |
| 3 | Compile and execute a local privilege-escalation exploit | Captured flag |
| 4 | Explain the mechanism of CVE-2022-0847 in their own words | Short write-up / viva |
| 5 | Locate the attack in host and/or CloudWatch logs | Detection answers (Part 6) |
| 6 | Recommend and apply remediation | Remediation step + failed re-exploit |

### Framework mapping

The exercise touches the opening phases of common models, which makes a good
lecture tie-in:

- **Cyber Kill Chain:** Reconnaissance → Exploitation → Actions on Objectives.
- **MITRE ATT&CK:** `T1595` (Active Scanning), `T1068` (Exploitation for
  Privilege Escalation), `T1003`/credential access when editing `/etc/passwd`,
  and defensive `DS0017` (command/process logging) for the detection half.

## Suggested session flow (2–3 hours)

1. **(20 min) Lecture / pre-read.** Walk through
   [cve-2022-0847-dirtypipe.md](cve-2022-0847-dirtypipe.md). Emphasize the
   pipe + page-cache + `splice()` chain.
2. **(15 min) Setup.** Students import the OVA (or you hand out a ready cloud
   stack) and verify the kernel version.
3. **(20 min) Recon.** Enumerate services, users, and `setuid` binaries.
4. **(30 min) Exploit.** Build and run both exploit variants; capture the flag.
5. **(30 min) Detection.** The defensive half — this is where the real learning
   is. Have them build a timeline from logs.
6. **(15 min) Remediation + debrief.** Patch, re-test, discuss what would have
   stopped or caught the attack earlier.

## Flags

The Ansible playbooks create a single root-only flag:

- **Location:** `/var/www/restricted.txt` (`0640 root:root`)
- **Value:** `RUCR{dirty_pipe_root_flag}`

Because it is readable only by root, possession of the exact string is proof the
student reached root. To issue **per-student unique flags**, override the flag
variables at run time:

```bash
ansible-playbook -i inventory.txt main_debian.yml \
  -e flag_text="RUCR{team07_$(openssl rand -hex 4)}"
```

(The playbooks expose `flag_text`, `flag_path`, `lab_user_password`, and
`lab_users` as variables — see the top of `main_debian.yml` / `main_redhat.yml`.)

## Grading rubric (example, 100 pts)

| Criterion | Points |
|---|---|
| Correct kernel/vuln assessment with evidence | 10 |
| Recon findings (services, users, setuid list) | 15 |
| Flag captured via `exploit-1` | 15 |
| Flag captured via `exploit-2` | 15 |
| Clear explanation of the CVE mechanism | 20 |
| Detection write-up / log timeline | 15 |
| Remediation performed and re-exploit fails | 10 |

## Running it safely for a class

- Put every VM on host-only/NAT; never bridge to campus networks.
- For the cloud track, deploy one stack per student/team, set each
  `admin_cidr` to that student's IP, and set a calendar reminder to run
  `terraform destroy` after the session. Leftover stacks cost money and are a
  security liability.
- Rotate `lab_user_password` and `flag_text` between cohorts so answers from a
  previous class don't carry over.

## Resetting between cohorts

- **VM:** revert each VM to a clean pre-lab snapshot (take one right after the
  OVA import, before provisioning).
- **AWS:** `terraform destroy` then `terraform apply` gives a fresh instance,
  new key, and (if you randomized it) a new flag.

## Extending the range

Ideas for follow-on labs:

- Add `auditd`/`aide` and make detection a graded objective.
- Introduce a second, patched host and have students explain why the same
  exploit fails on it.
- Add a web-app vulnerability on the Nginx/Apache tier for a broader
  recon-to-foothold chain before the local escalation.
