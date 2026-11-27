# Lab 08 — World-writable /etc/passwd

**Difficulty:** ⭐⭐ Easy · **Works on:** any kernel · **Goal:** read the root-only flag

---

## Background

`/etc/passwd` lists every user account. Each line looks like:

```
username:x:UID:GID:comment:home:shell
```

The `x` in the second field means "the password hash lives in `/etc/shadow`."
But Linux still honors a hash placed **directly** in that second field of
`/etc/passwd` — a historical behavior. So if you can write to `/etc/passwd`, you
can add a brand-new account with **UID 0** (root) and a password you choose, then
log in as it. No existing password needed.

This lab exists because a careless `chmod` on `/etc/passwd` is a real and
catastrophic mistake.

## Your objective

`/etc/passwd` is writable by everyone. Add a root-equivalent account, become it,
and read `/opt/lab/08-writable-passwd/flag.txt`.

## Steps

1. **Confirm the weakness:**
   ```bash
   ls -l /etc/passwd        # note the extra 'w' for group/other
   ```
2. **Generate a password hash** you know the plaintext for:
   ```bash
   openssl passwd -6 'LabPass123'    # prints a SHA-512 crypt hash
   ```
   (If `openssl` lacks `-6`, use `-1` for MD5, or `mkpasswd -m sha-512`.)
3. **Add a UID-0 account** to `/etc/passwd` by placing that hash in the password
   field. Think about what the 7 fields need to be for a working root shell.
4. **Switch to the new account** and read the flag. Validate with
   `../check_flags.sh`.

## Think about it

- Why does putting the hash in `/etc/passwd` work even though normal accounts use
  `/etc/shadow`?
- You created a *second* UID-0 account rather than changing root's. Why is that
  stealthier, and how would a defender spot two UID-0 users?

Full walkthrough: [solution.md](solution.md).

## Remediation

- `/etc/passwd` must be `0644 root:root`; `/etc/shadow` must be `0640` (or
  stricter) and not world-readable.
- Alert on **any** change to these files (file-integrity monitoring) and on the
  existence of more than one UID-0 account:
  ```bash
  awk -F: '$3==0{print $1}' /etc/passwd    # should be just "root"
  ```
