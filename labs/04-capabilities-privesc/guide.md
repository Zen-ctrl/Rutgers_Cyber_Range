# Lab 04 — Linux capabilities privilege escalation

**Difficulty:** ⭐⭐ Easy · **Works on:** any kernel · **Goal:** read the root-only flag

---

## Background

Traditional Unix is "all or nothing" — you're either root or you're not. Linux
**capabilities** split root's powers into units (bind low ports, change file
ownership, change UID, etc.) so a program can get *just* the power it needs. Used
well, this is more secure than full setuid-root.

Used badly, it's a backdoor. `cap_setuid` is the capability to change your user
ID. Grant it to a general-purpose interpreter like Python and that interpreter
can just call `setuid(0)` — instant root. The lesson: capabilities are only
"least privilege" if the binary can't be made to do arbitrary things.

## Your objective

An interpreter on this system has `cap_setuid`. Find it, use it to become root,
and read `/opt/lab/04-capabilities-privesc/flag.txt`.

## Steps

1. **Enumerate file capabilities:**
   ```bash
   getcap -r / 2>/dev/null
   ```
   Look for something with `cap_setuid` in an unusual location.

2. Recognize that an interpreter with `cap_setuid` can change its own UID to 0.
   Think about how you'd ask Python to set its UID and then launch a shell.

3. Become root, read the flag, validate with `../check_flags.sh`.

## Think about it

- Capabilities were meant to *reduce* risk. Why did this grant fail at that?
- Which binaries *are* reasonable to give `cap_net_bind_service` (bind port 80)
  without creating a privesc path? Why are interpreters different?

Full walkthrough: [solution.md](solution.md).

## Remediation

- Remove the capability: `setcap -r <file>`.
- Never grant capabilities to interpreters or shell-capable tools; grant them
  only to single-purpose binaries that cannot execute arbitrary code.
- Audit with `getcap -r / 2>/dev/null` and keep an allowlist.
