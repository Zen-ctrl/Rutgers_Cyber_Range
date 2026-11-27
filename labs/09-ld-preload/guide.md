# Lab 09 — LD_PRELOAD via sudo env_keep

**Difficulty:** ⭐⭐⭐ Medium · **Works on:** any kernel · **Goal:** read the root-only flag

---

## Background

When a program starts, the **dynamic linker** loads the shared libraries it
needs. The `LD_PRELOAD` environment variable tells the linker to load a library
of *your* choosing **first** — a legitimate feature used for debugging and
instrumentation. Any function in a preloaded library runs inside the target
process; a library with a *constructor* runs code the moment the program starts.

`sudo` normally **strips** `LD_*` variables for exactly this reason. But sudoers
can be told to keep them with `Defaults env_keep += "LD_PRELOAD"`. If that's set
and you're allowed to run *any* command as root via sudo, you can preload your
own library and it executes **as root**.

## Your objective

Sudo is configured to keep `LD_PRELOAD`, and you may run one command as root.
Abuse this to get a root shell and read `/opt/lab/09-ld-preload/flag.txt`.

## Steps

1. **Check your sudo rights and the env config:**
   ```bash
   sudo -l
   ```
   Note both the kept `LD_PRELOAD` and the command you're allowed to run.
2. **Write a tiny shared library** whose *constructor* launches a root shell.
   (Look up the GCC `__attribute__((constructor))` function attribute.)
3. **Compile it** as a shared object (`-shared -fPIC`).
4. **Run the allowed sudo command with `LD_PRELOAD` pointing at your library.**
   The constructor fires as root before the command even does its work.
5. Read the flag; validate with `../check_flags.sh`.

## Think about it

- Why does `sudo` strip `LD_*` by default? What class of attack is that
  defending against?
- The allowed command was just `id`. Did the command itself matter, or only that
  it ran as root with your library preloaded?

Full walkthrough: [solution.md](solution.md).

## Remediation

- Never add `LD_PRELOAD` (or `LD_LIBRARY_PATH`) to `env_keep`/`env_check`.
- Keep `Defaults env_reset` (the default) so sudo scrubs the environment.
- Grant sudo only to specific, non-interactive commands, and audit
  `/etc/sudoers` + `/etc/sudoers.d/*` for dangerous `Defaults`.
