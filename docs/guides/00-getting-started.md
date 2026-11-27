# Getting started (absolute beginner's guide)

New to Linux, virtual machines, or the command line? Start here. By the end you
will have the range running and know enough to attempt Lab 01.

---

## 1. Mental model: what is this range?

You will run a **target machine** — a Linux computer that is intentionally weak.
Your job is to act as an attacker, break in or escalate your privileges, and
then as a defender, understand and fix what you did. Nothing you do here touches
the internet or your real computer, as long as you keep the VM isolated.

Two ways to run the target:

- **A virtual machine on your laptop** (recommended for learning) — a whole
  computer simulated in software by a *hypervisor*.
- **In AWS** — the same idea, but the computer lives in the cloud. See
  [aws-deployment.md](../aws-deployment.md).

## 2. Set up a virtual machine

1. Install a hypervisor:
   - **VirtualBox** (free, all platforms): <https://www.virtualbox.org/>
   - **VMware Workstation / Fusion** (also works).
2. Download the lab OVA (a packaged VM image):
   <https://drive.google.com/drive/folders/1ANb-LaDyDZGe_ZivHizJ7Gqs2xRV9Dbk?usp=share_link>
3. Import it: in VirtualBox, **File → Import Appliance**; in VMware,
   **File → Open**.
4. **Before starting it**, set the network adapter to **Host-Only** or **NAT**.
   This keeps the vulnerable box off your real network. (Settings → Network.)
5. Start the VM and log in: user `exploit`, password `exploit`.

## 3. Command-line survival kit

You'll work in a **terminal**. Here are the commands you'll use constantly:

| Command | What it does |
|---|---|
| `pwd` | print the directory you're in |
| `ls -la` | list files, including hidden ones, with permissions |
| `cd /path` | change directory |
| `cat file` | print a file's contents |
| `less file` | scroll through a file (`q` to quit) |
| `whoami` / `id` | who am I? what are my user/group IDs? |
| `sudo <cmd>` | run a command as root (if allowed) |
| `find / -name foo 2>/dev/null` | search the filesystem, hiding errors |
| `man <cmd>` | read the manual for a command |

### Reading permissions

`ls -l` shows something like `-rwsr-xr-x 1 root root ... find`:

- The first 10 characters are the type + permissions.
- `rwx` = read/write/execute, repeated for **owner**, **group**, **others**.
- An **`s`** where you'd expect `x` on the owner means the **SUID** bit is set —
  that file runs as its owner. This single detail is the heart of Lab 01.

## 4. Install Ansible and the labs on the VM

Ansible is the tool that sets up the vulnerabilities for each lab.

```bash
# Option A: use the provided installer
cd "Bare Metal Setup - Rutgers Cyber Range/baremetal setup installer"
chmod +x linux-installer.sh && ./linux-installer.sh

# Option B: do it directly
sudo apt update && sudo apt install -y ansible git
```

Get the repository onto the VM (if it isn't already):

```bash
git clone https://github.com/Zen-ctrl/Rutgers_Cyber_Range.git
cd Rutgers_Cyber_Range
```

## 5. Deploy your first lab

```bash
cd labs
./lab_launcher.sh deploy 01     # SUID lab
```

Then open [Lab 01's guide](../../labs/01-suid-privesc/guide.md) and work through
it. When you capture the flag:

```bash
./check_flags.sh 'RUCR{...}'
```

## 6. Golden rules

- **Enumerate before you exploit.** 90% of the work is looking carefully. The
  [privesc methodology](linux-privesc-methodology.md) is your checklist.
- **Understand, don't memorize.** Each lab's "Think about it" section matters
  more than the flag.
- **Always do the defense half.** Knowing how to *fix* a weakness is the point.
- **Keep it isolated.** See [../../SECURITY.md](../../SECURITY.md).

## Where to go next

- [Linux privilege-escalation methodology](linux-privesc-methodology.md)
- [Lab catalog](../../labs/README.md)
- [Glossary](glossary.md) — look up any unfamiliar term.
