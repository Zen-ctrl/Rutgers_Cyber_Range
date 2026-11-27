#!/usr/bin/env bash
#
# lab_launcher.sh — deploy, list, and reset Scarlet Castle Cyber Range labs
# -----------------------------------------------------------------------------
# A friendly menu around the per-lab Ansible playbooks. Run it ON the target VM.
#
#   ./lab_launcher.sh                 # interactive menu
#   ./lab_launcher.sh list            # list labs
#   ./lab_launcher.sh deploy 01       # deploy lab 01 (prefix match)
#   ./lab_launcher.sh deploy all      # deploy every lab
#   ./lab_launcher.sh reset           # remove all lab artifacts
#
# Each lab lives in labs/<id>/deploy.yml and is a self-contained Ansible play.
#
# ⚠️ These labs intentionally weaken the host. Run only on an isolated VM.
# -----------------------------------------------------------------------------

set -euo pipefail

cd "$(dirname "$(readlink -f "$0")")"
LAB_DIRS=(); while IFS= read -r d; do LAB_DIRS+=("$d"); done < <(find . -maxdepth 1 -type d -name '[0-9][0-9]-*' | sort)

need_ansible() {
  if ! command -v ansible-playbook >/dev/null 2>&1; then
    echo "ansible-playbook not found. Install it first, e.g.:" >&2
    echo "  sudo apt install -y ansible    # or run baremetal setup installer/linux-installer.sh" >&2
    exit 1
  fi
}

list_labs() {
  echo "Available labs:"
  for d in "${LAB_DIRS[@]}"; do
    local id name
    id="$(basename "$d")"
    name="$(sed -n 's/^# *TITLE: *//p' "$d/deploy.yml" 2>/dev/null | head -1)"
    printf "  %-26s %s\n" "$id" "${name:-}"
  done
}

deploy_lab() {
  need_ansible
  local target="$1" matched=0
  if [[ "${target}" == "all" ]]; then
    for d in "${LAB_DIRS[@]}"; do
      echo "=== Deploying $(basename "$d") ==="
      sudo ansible-playbook "$d/deploy.yml"
    done
    return
  fi
  for d in "${LAB_DIRS[@]}"; do
    if [[ "$(basename "$d")" == "${target}"* ]]; then
      echo "=== Deploying $(basename "$d") ==="
      sudo ansible-playbook "$d/deploy.yml"
      matched=1
    fi
  done
  [[ "${matched}" -eq 1 ]] || { echo "No lab matches '${target}'." >&2; list_labs; exit 1; }
}

reset_all() {
  if [[ -x ./reset_labs.sh ]]; then ./reset_labs.sh; else
    echo "reset_labs.sh not found or not executable." >&2; exit 1
  fi
}

menu() {
  echo "=================================================="
  echo " Rutgers Scarlet Castle Cyber Range — Lab Launcher"
  echo "=================================================="
  list_labs
  echo
  echo "Commands: deploy <id|all> | reset | list | quit"
  while true; do
    read -r -p "launcher> " cmd arg
    case "${cmd:-}" in
      deploy) deploy_lab "${arg:-}";;
      reset)  reset_all;;
      list)   list_labs;;
      quit|exit|q) break;;
      "") ;;
      *) echo "Unknown command: ${cmd}";;
    esac
  done
}

case "${1:-menu}" in
  list)   list_labs;;
  deploy) shift; deploy_lab "${1:-}";;
  reset)  reset_all;;
  menu)   menu;;
  *) echo "Usage: $0 [list|deploy <id|all>|reset]"; exit 1;;
esac
