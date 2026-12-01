#!/usr/bin/env bash
#
# check_flags.sh — self-service flag validator for the Scarlet Castle Cyber Range
# -----------------------------------------------------------------------------
# Students paste a flag they captured and this script tells them whether it is
# correct and which lab it belongs to — WITHOUT the plaintext flags ever being
# stored here (only their SHA-256 hashes are). That means reading this file
# does not spoil the answers.
#
# Usage:
#   ./check_flags.sh 'RUCR{...}'      # check one flag
#   ./check_flags.sh                  # interactive prompt
#   ./check_flags.sh --progress       # show how many flags you've verified
#
# Progress is tracked locally in ~/.rucr_progress (just a list of solved labs).
# -----------------------------------------------------------------------------

set -euo pipefail

PROGRESS_FILE="${HOME}/.rucr_progress"

# Map of "lab-id|SHA-256(flag)". Plaintext flags are intentionally absent.
FLAGS=(
  "01-suid-privesc|a3762678ce244f6ef9f71478d5ef17ed19abe3a5b297117fd734f2df4a122aef"
  "02-sudo-misconfig|d1f13e8dfa547de597d243114411caa911d3e25a5a0b502cf0e01419ea931a92"
  "03-cron-privesc|265250b4564b2fde86f10ab53aee5a6cab5b2aceec3be46a71b466245cee1abd"
  "04-capabilities-privesc|057cda75c36ebb2cd02b6ab89194f6f0b884b4e5a5980a195381295b149a59e5"
  "05-path-hijack|2b65245e84c1a3f4ef31642a676dd136a4151dc22713a0b09e92b38fee592ecf"
  "08-writable-passwd|9559e17122d6b1bd8f529ede432867cb960d1901a528015173143348e4bcc1b8"
  "09-ld-preload|4b67877c358f475fbfaeb294f1620ae648ee0a6e570b76b94dab7f97c1fa864b"
  "10-binary-exploitation|ff321fe9e81d8962881155af15762e2be107078f28044136de5432397da31136"
  "06-web-exploitation (command injection)|d0d0c01c6e626c4f7d8c8f65410c1afa0e4d239bfbba46ad56091573a0233429"
  "06-web-exploitation (local file inclusion)|0d312d2acdbf788a5d821ccf36759d91f00daee19a10562dcce0b3daf2c4d2a0"
  "06-web-exploitation (SQL injection)|9b629388dc3f9cad0cd9a24d58bc7ca8a36de9b5426c772acdd0644218a4693f"
  "06-web-exploitation (reflected XSS)|79ac97fd0801658c76cc6738ac07ee65b06bda351e45212f885a4e8b796577f7"
  "dirty-pipe (bare-metal lab)|8eacbdeb248059aabdc59881b2a8df457325322d080ff63e8fa70a963f079002"
)

TOTAL=${#FLAGS[@]}

sha256() { printf '%s' "$1" | sha256sum | cut -d' ' -f1; }

show_progress() {
  local solved=0
  [[ -f "${PROGRESS_FILE}" ]] && solved=$(sort -u "${PROGRESS_FILE}" | grep -c . || true)
  echo "Progress: ${solved}/${TOTAL} flags verified."
  if [[ -f "${PROGRESS_FILE}" ]]; then
    echo "Solved:"
    sort -u "${PROGRESS_FILE}" | sed 's/^/  [x] /'
  fi
}

check_one() {
  local candidate="$1" h lab id hash
  h="$(sha256 "${candidate}")"
  for lab in "${FLAGS[@]}"; do
    id="${lab%%|*}"
    hash="${lab##*|}"
    if [[ "${h}" == "${hash}" ]]; then
      echo "✅ Correct! That is the flag for: ${id}"
      echo "${id}" >> "${PROGRESS_FILE}"
      show_progress
      return 0
    fi
  done
  echo "❌ Not a valid flag. Check for typos — flags look like RUCR{...} and are case-sensitive."
  return 1
}

case "${1:-}" in
  --progress|-p) show_progress ;;
  "")
    read -r -p "Paste your flag: " flag
    check_one "${flag}"
    ;;
  *) check_one "$1" ;;
esac
