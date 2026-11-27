#!/usr/bin/env bash
#
# enumerate.sh — a teaching-sized local privilege-escalation enumeration script
# -----------------------------------------------------------------------------
# Runs the checks from docs/guides/linux-privesc-methodology.md and prints what
# it finds, so you can see the methodology in action. It is intentionally small
# and readable — read the source to learn what each check looks for. For real
# engagements, tools like LinPEAS and lse.sh are far more thorough.
#
# Run it as the UNPRIVILEGED user you're trying to escalate from:
#   ./enumerate.sh
#
# It only READS. It changes nothing.
# -----------------------------------------------------------------------------

set -uo pipefail

hr()  { printf '\n\033[1;36m== %s ==\033[0m\n' "$1"; }
note(){ printf '  %s\n' "$1"; }

hr "Who am I"
id
note "hostname: $(hostname 2>/dev/null)"

hr "OS and kernel (check against known CVEs, e.g. Dirty Pipe = 5.8..5.16)"
uname -a
[ -r /etc/os-release ] && grep -E '^(NAME|VERSION)=' /etc/os-release

hr "SUID binaries (abuse via GTFOBins -> Lab 01)"
find / -perm -4000 -type f 2>/dev/null | while read -r f; do
  note "$f"
done

hr "SGID binaries"
find / -perm -2000 -type f 2>/dev/null | while read -r f; do
  note "$f"
done

hr "Sudo rights (interpreters/editors/pagers = root -> Lab 02)"
sudo -n -l 2>/dev/null || note "sudo requires a password here (try 'sudo -l' interactively)"

hr "Scheduled jobs (writable root-run scripts -> Lab 03)"
note "/etc/crontab:"; sed -n '1,40p' /etc/crontab 2>/dev/null
note "/etc/cron.d/:"; ls -la /etc/cron.d/ 2>/dev/null
for c in /etc/cron.d/*; do [ -f "$c" ] && { note "--- $c"; cat "$c"; }; done 2>/dev/null

hr "File capabilities (cap_setuid etc. -> Lab 04)"
if command -v getcap >/dev/null 2>&1; then
  getcap -r / 2>/dev/null | while read -r line; do note "$line"; done
else
  note "getcap not installed (sudo apt install libcap2-bin)"
fi

hr "Your PATH (a writable/early '.' dir is dangerous -> Lab 05)"
note "PATH=$PATH"
echo "$PATH" | tr ':' '\n' | while read -r d; do
  [ -n "$d" ] && [ -w "$d" ] && note "WRITABLE PATH entry: $d"
done

hr "World-writable files (excluding /proc,/sys) — top 30"
find / -xdev -type f -perm -0002 2>/dev/null | grep -vE '^/(proc|sys)' | head -30 \
  | while read -r f; do note "$f"; done

hr "Interesting readable spots / possible secrets"
for p in /var/backups /opt /srv /var/www; do
  # shellcheck disable=SC2012  # ls is fine here: human-readable lab output
  [ -d "$p" ] && { note "$p:"; ls -la "$p" 2>/dev/null | sed 's/^/    /'; }
done
note "Searching common config for secrets (first 10 hits)..."
grep -RiaslE 'password|secret|api[_-]?key' /etc /var/www 2>/dev/null | head -10 \
  | while read -r f; do note "possible secret in: $f"; done

hr "Listening services (local attack surface)"
ss -tlnp 2>/dev/null || netstat -tlnp 2>/dev/null

hr "Done"
note "Match findings to labs using docs/guides/linux-privesc-methodology.md"
