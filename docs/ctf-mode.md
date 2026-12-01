# CTF mode

Run the range as a Capture-The-Flag competition. Each lab hides a flag in the
form `RUCR{...}` that you can only read after completing the challenge. Points
scale with difficulty.

---

## The board

| Challenge | Category | Difficulty | Points |
|---|---|---|:---:|
| [01 — SUID binary](../labs/01-suid-privesc/guide.md) | Privesc | ⭐ | 100 |
| [02 — Sudo misconfig](../labs/02-sudo-misconfig/guide.md) | Privesc | ⭐ | 100 |
| [03 — Cron job](../labs/03-cron-privesc/guide.md) | Privesc | ⭐⭐ | 150 |
| [04 — Capabilities](../labs/04-capabilities-privesc/guide.md) | Privesc | ⭐⭐ | 150 |
| [05 — PATH hijack](../labs/05-path-hijack/guide.md) | Privesc | ⭐⭐⭐ | 250 |
| [08 — Writable /etc/passwd](../labs/08-writable-passwd/guide.md) | Privesc | ⭐⭐ | 150 |
| [09 — LD_PRELOAD via sudo](../labs/09-ld-preload/guide.md) | Privesc | ⭐⭐⭐ | 150 |
| [06a — Command injection](../labs/06-web-exploitation/guide.md) | Web | ⭐⭐⭐ | 200 |
| [06b — Local File Inclusion](../labs/06-web-exploitation/guide.md) | Web | ⭐⭐ | 150 |
| [06c — SQL injection](../labs/06-web-exploitation/guide.md) | Web | ⭐⭐⭐ | 200 |
| [06d — Reflected XSS](../labs/06-web-exploitation/guide.md) | Web | ⭐⭐ | 150 |
| [10 — Binary exploitation](../labs/10-binary-exploitation/guide.md) | Binary | ⭐⭐⭐⭐ | 350 |
| [Dirty Pipe](bare-metal-lab.md) | Kernel CVE | ⭐⭐⭐ | 300 |
| **Total** | | | **2400** |

Lab 07 (blue team) has no capture flag — score it under
[detection scoring](#scoring-detection-blue-team) below.

## Rules of engagement

1. Attack **only** the range VM/stack assigned to you.
2. No attacking other players' machines or the scoreboard infrastructure.
3. Flags are case-sensitive and always look like `RUCR{...}`.
4. Don't share flags; share *methodology* after the event.

## How players submit flags

Self-service validation is built in — no central server required:

```bash
cd labs
./check_flags.sh 'RUCR{...}'     # validates and records progress
./check_flags.sh --progress      # how many you've solved
```

`check_flags.sh` stores only SHA-256 hashes of the flags, so reading the script
does not reveal them.

Prefer a GUI? Open [`labs/scoreboard/index.html`](../labs/scoreboard/index.html)
in a browser: paste flags, watch your score and progress bar fill in, and have
it all saved locally. It hashes entirely in-browser, so it works offline and
stores no answers in the page.

## Setup for organizers

1. Deploy one isolated VM (or AWS stack) per player/team.
2. On each, deploy all labs:
   ```bash
   cd labs && ./lab_launcher.sh deploy all
   ```
3. For **unique per-team flags** (so flags can't be shared), override the flag
   variables at deploy time, e.g.:
   ```bash
   sudo ansible-playbook labs/01-suid-privesc/deploy.yml \
     -e flag_text="RUCR{team03_$(openssl rand -hex 4)}"
   ```
   If you use unique flags, maintain your own answer key and either hand out a
   patched `check_flags.sh` (with the new hashes) or collect submissions
   manually. Compute a hash with:
   ```bash
   printf '%s' 'RUCR{...}' | sha256sum
   ```
4. Between rounds, reset:
   ```bash
   cd labs && ./lab_launcher.sh reset
   ```

## Suggested formats

- **Jeopardy (default):** players pick challenges in any order; points as above.
- **Linear/story:** require 06 (web foothold) before privesc, mirroring a real
  intrusion chain.
- **Attack/Defense:** one team hardens the box (see
  [detection & logging](guides/detection-and-logging.md)) while another attacks;
  score on flags captured vs. attacks detected.

## Scoring detection (blue team)

Award points for *defense*, not just offense:

- +100 per lab for a working detection rule (auditd/log alert) that fires on the
  attack.
- +150 for a correct incident timeline reconstructed from logs alone.

See the [instructor guide](instructor-guide.md) for a full rubric.
