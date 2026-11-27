# AWS cloud track — deploy, access, and tear down

This guide stands the range up in AWS with Terraform. It is the better choice
when several students need shared access, or when the goal is to practice
infrastructure-as-code and cloud recon alongside the host exercises.

> ⚠️ Cost and exposure both apply here. You pay for what runs, and the host is
> deliberately weak. **Scope access to yourself and run `terraform destroy`
> when you finish.** See [SECURITY.md](../SECURITY.md).

---

## What gets built

Running `terraform apply` creates, in one region:

- a VPC (`10.10.0.0/16`) with a public subnet, internet gateway, and routing;
- one EC2 instance (Ubuntu) with a static Elastic IP;
- a security group: **80/443 open to the internet** (for recon), **22
  restricted to `admin_cidr`**;
- an IAM instance role scoped to **only** SSM + CloudWatch;
- a CloudWatch log group receiving auth, syslog, kernel, and Nginx logs;
- a generated SSH key pair, registered with AWS;
- Nginx serving the lab landing page, plus lab user accounts (via Ansible).

See [architecture.md](architecture.md) for the diagram and the provisioning
order.

## Prerequisites

1. **An AWS account** you are comfortable treating as disposable.
2. **AWS CLI** — install and configure credentials:
   ```bash
   aws configure        # enter Access Key, Secret, default region, output
   aws sts get-caller-identity    # confirm it works
   ```
   Install instructions by OS are in the repo's history, or at
   <https://aws.amazon.com/cli/>.
3. **Terraform** ≥ 1.3 — <https://developer.hashicorp.com/terraform/downloads>.
   Confirm with `terraform version`.

## Configure the deployment

Everything tunable lives in `cyberrange/hackbox-tf/var.auto.tfvars`:

```hcl
env            = "live"
Owner          = "Rutgers-ADM"
Project        = "hackerbox"
main_region    = "us-east-1"

vpc_cidr                  = "10.10.0.0/16"
public_cidr_blocks        = ["10.10.0.0/24", "10.10.1.0/24"]
public_availability_zones = ["us-east-1a", "us-east-1b"]

admin_cidr        = "0.0.0.0/0"          # <-- CHANGE THIS
ec2-ami           = "ami-0b0ea68c435eb488d"   # us-east-1 Ubuntu
ec2-instance_type = "t3a.small"
ec2-volume_size   = 40
```

```hcl
deploy_labs       = false          # set true to auto-install privesc labs 01-05
```

**Before you apply, do two things:**

1. **Lock down SSH.** Set `admin_cidr` to your own public IP as a `/32`:
   ```bash
   echo "$(curl -s https://checkip.amazonaws.com)/32"
   # e.g. 203.0.113.5/32  -> put that in admin_cidr
   ```
2. **Match the AMI to the region.** AMI IDs are region-specific. If you change
   `main_region`, replace `ec2-ami` with an Ubuntu AMI for that region
   (find one in the EC2 console's AMI catalog, or with `aws ec2 describe-images`).

## Deploy

```bash
cd cyberrange/hackbox-tf
terraform init       # download providers, set up state
terraform plan       # review exactly what will be created
terraform apply      # type 'yes' to build it
```

Terraform will build the network and instance, then SSH in to configure Nginx,
the lab users, and CloudWatch. When it finishes, note the outputs — in
particular `intance_public_ip` (the Elastic IP).

## Access the instance

**Option A — SSM Session Manager (no open SSH port needed):**
```bash
aws ssm start-session --target <instance-id>
```
`<instance-id>` is the `intance_id` output. This works because the instance role
grants SSM permissions — a cleaner access path than exposing SSH.

**Option B — SSH with the generated key:**
Terraform writes the private key to `hackerbox-live-key.pem` in the working
directory (git-ignored). Then:
```bash
chmod 600 hackerbox-live-key.pem
ssh -i hackerbox-live-key.pem ubuntu@<elastic-ip>
```

Browse the web page at `http://<elastic-ip>/`.

## Suggested exercises (cloud)

- **Recon from outside:** `nmap -sV <elastic-ip>` — what is exposed, and does it
  match the security group you deployed?
- **Enumerate the host:** services (`ss -tlnp`), the Nginx config, the lab users
  created by Ansible (`cat /etc/passwd`, `getent group usersgroup`).
- **Log analysis in CloudWatch:** open the `hackerbox-live-logs` group in the
  CloudWatch console and correlate your own SSH logins with `auth.log`.

### Optional: auto-deploy the privesc labs

Set `deploy_labs = true` in `var.auto.tfvars` and `terraform apply`. Terraform
will install the five **kernel-independent** privilege-escalation labs
(`labs/01`–`05`) on the instance after setup — perfect for the cloud box, whose
patched kernel rules out Dirty Pipe. (The web lab, `06`, is skipped here because
it installs Apache, which would clash with this stack's Nginx on port 80.)

Then log in and attack as an unprivileged user (e.g. via SSM or SSH, then `su`
to a non-root account), using the
[privesc methodology](guides/linux-privesc-methodology.md). To re-provision after
editing a lab: `terraform taint 'null_resource.deploy_labs[0]' && terraform apply`.

> ⚠️ This intentionally weakens the host. Only enable it on an isolated training
> account with `admin_cidr` locked to your own IP.

### Optional: make the cloud host Dirty-Pipe-vulnerable

The default AMI's kernel is patched, so the cloud box is **not** vulnerable to
CVE-2022-0847 out of the box. To run the escalation lab here, install a 5.8
kernel using `ec2_init/kernal-upgrade.sh` as a template:

```bash
# on the instance, only on a stack whose admin_cidr is locked to you
sudo bash kernal-upgrade.sh   # installs a 5.8 kernel, then reboots
```

Do this **only** on an isolated stack with SSH locked to your IP. A vulnerable,
internet-reachable host is a liability to everyone, not just you.

## Tear down (important)

```bash
cd cyberrange/hackbox-tf
terraform destroy    # type 'yes'
```

This removes the instance, Elastic IP, VPC, key pair, and log group so you stop
paying and stop exposing a weak host. Confirm in the AWS console that nothing is
left running.

## Notes

- **State files** (`terraform.tfstate*`) and the `*.pem` key contain secrets and
  are git-ignored. For shared/class use, move state to a remote backend (an
  encrypted S3 bucket + DynamoDB lock table) instead of local files.
- **CloudWatch log retention** is set to 30 days (`cloudwatch.tf`); adjust to
  taste.

Problems? See [troubleshooting.md](troubleshooting.md).
