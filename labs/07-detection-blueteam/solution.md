# Lab 07 — Solution / answer key

> Example queries and the events you should expect. This is a defensive lab, so
> "solving" it means producing the detections and timeline, not a flag.

## Example detections per attack

```bash
# Lab 01 (SUID find) and 04/05/09 (setuid to root)
sudo ausearch -k rucr_setuid_root -i | tail
# -> a process calling setuid(0); correlate with rucr_exec to see which binary

# Lab 01 / 03 (setting the setuid bit on a file)
sudo ausearch -k rucr_chmod -i | tail
# -> chmod with mode 04755 on /tmp/rootbash or a lab binary

# Lab 02 / 09 (sudoers)
sudo ausearch -k rucr_sudoers -i | tail
# plus the sudo call itself:
sudo grep -E 'sudo:.*(awk|id)' /var/log/auth.log | tail

# Lab 03 (cron)
sudo ausearch -k rucr_cron -i | tail         # the /etc/cron.d change at deploy
sudo ausearch -k rucr_exec -i | grep -i backup   # the script running as root

# Lab 08 (writable /etc/passwd)
sudo ausearch -k rucr_passwd -i | tail       # the append to /etc/passwd

# Follow any attacker's commands
sudo ausearch -k rucr_exec -i | tail -n 50
```

## Task 2 — example timeline (Lab 05, PATH hijack)

```
T+0   rucr_exec     student01 runs /opt/lab/05-path-hijack/statuscheck
T+0   rucr_setuid_root  statuscheck calls setuid(0)
T+0   rucr_exec     /bin/sh -c id  ->  executes /tmp/id (attacker's script)
T+0   rucr_exec     /tmp/id spawns /bin/bash   <-- privileged shell from /tmp
```
The tell-tale: a **privileged** process executed a binary from a user-writable
path (`/tmp`). That's the basis for your Task 3 rule.

## Task 3 — example custom rule

Flag execution of anything under `/tmp` (tune to taste):
```
-a always,exit -F arch=b64 -S execve -F dir=/tmp -F key=rucr_exec_tmp
```
Load and test:
```bash
echo '-a always,exit -F arch=b64 -S execve -F dir=/tmp -k rucr_exec_tmp' \
  | sudo tee /etc/audit/rules.d/rucr-custom.rules
sudo augenrules --load
# re-run Lab 05, then:
sudo ausearch -k rucr_exec_tmp -i | tail
```

## Task 4 — reducing noise (discussion answer)

`rucr_exec` logs every `execve`. To keep signal and cut noise you might:
- Only audit execs that follow a UID transition to 0 (hard in pure auditd —
  often done downstream in the SIEM by correlating `rucr_setuid_root` with the
  next `rucr_exec`).
- Watch only high-value directories (`/tmp`, homes) for execs, as in Task 3.
- Drop known-good service executions by path.

Trade-off: the narrower the rule, the less noise but the greater the chance an
attacker does something you didn't anticipate. Defense-in-depth means pairing
broad collection (shipped off-host) with sharp, alerting rules.

## Expected key → lab mapping (answer key)

| Key | Fires for |
|---|---|
| `rucr_setuid_root` | 01, 04, 05, 09 |
| `rucr_chmod` | 01, 03 |
| `rucr_sudoers` | 02, 09 (at deploy) |
| `rucr_cron` | 03 (at deploy + each run) |
| `rucr_passwd` | 08 |
| `rucr_exec` | all (the attacker's commands) |
