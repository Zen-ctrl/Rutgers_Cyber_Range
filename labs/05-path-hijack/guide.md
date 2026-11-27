# Lab 05 — PATH hijacking

**Difficulty:** ⭐⭐⭐ Medium · **Works on:** any kernel · **Goal:** read the root-only flag

---

## Background

When a program runs a command by **name only** (e.g. `id` instead of
`/usr/bin/id`), the shell searches the directories in your `$PATH`, left to
right, and runs the first match. If a **setuid-root** program does this, you can
create your own `id` in a directory you control, put that directory first in
`$PATH`, and your version runs with root privileges.

The vulnerable helper here also calls `setuid(0)` before running the command,
which means the shell it spawns keeps root privileges (it doesn't drop them),
making the hijack effective.

## Your objective

`/opt/lab/05-path-hijack/statuscheck` is a setuid-root helper. Make it run *your*
code as root and read `/opt/lab/05-path-hijack/flag.txt`.

## Steps

1. **Inspect the helper:**
   ```bash
   ls -l /opt/lab/05-path-hijack/statuscheck     # note the setuid 's' bit
   strings /opt/lab/05-path-hijack/statuscheck | grep -E '^id$'   # it calls "id"
   ```
2. **Create a malicious `id`** in a writable directory (your home, `/tmp`, …)
   that does whatever you want as root — for example, launch a shell.
3. **Put that directory first in `$PATH`** and run the helper so it finds *your*
   `id` instead of the real one.
4. Read the flag; validate with `../check_flags.sh`.

## Think about it

- Why does the order of directories in `$PATH` matter so much here?
- The real `id` lives in `/usr/bin`. How does putting `/tmp` first change which
  one runs?
- How would writing the program with `/usr/bin/id` (absolute path) have
  prevented this entirely?

Full walkthrough: [solution.md](solution.md).

## Remediation

- Always call external programs by **absolute path** in privileged code, and
  set a known-good `PATH` inside the program.
- Prefer `execve` with a fixed path over `system()`.
- Avoid setuid binaries that shell out at all.
