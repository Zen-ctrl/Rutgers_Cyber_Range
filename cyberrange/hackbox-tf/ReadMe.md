# Terraform provisioning — Rutgers Scarlet Castle Cyber Range (AWS)

This directory holds the Terraform that deploys the cyber range ("hackerbox") in
AWS: a VPC, a single EC2 target, a locked-down IAM role, CloudWatch logging, and
an Nginx web tier.

👉 **Full walkthrough — prerequisites, configuration, access, and teardown — is
in [`../../docs/aws-deployment.md`](../../docs/aws-deployment.md).** This file is
a quick reference for working in the Terraform itself.

> ⚠️ The target is intentionally vulnerable and the web ports are open to the
> internet. Scope `admin_cidr` to your own IP and run `terraform destroy` when
> finished. See [`../../SECURITY.md`](../../SECURITY.md).

## Run it

Set up AWS credentials locally (`aws configure`) so no keys live in the Terraform
files, then:

```bash
terraform init
terraform plan
terraform apply
```

Access the instance via AWS Session Manager (`aws ssm start-session --target
<instance-id>`) or SSH with the key Terraform generates
(`hackerbox-live-key.pem`, git-ignored). The public IP is the last output value.

## Configuration

`var.auto.tfvars` is the single place to set inputs (it works like an `.env`
file). Key values:

| Variable | What it controls |
|---|---|
| `main_region` | AWS region to deploy into. **AMI must match this region.** |
| `admin_cidr` | CIDR allowed to reach SSH. **Set to your own `/32`**, not `0.0.0.0/0`. |
| `ec2-ami` | AMI ID — region-specific; default is an `us-east-1` Ubuntu image. |
| `ec2-instance_type` / `ec2-volume_size` | Instance size and root disk (GB). |
| `vpc_cidr`, `public_cidr_blocks`, `public_availability_zones` | Network layout. |

## Layout

- `*.tf` — top-level resources wired together from the modules.
- `modules/` — reusable `vpc`, `ec2`, `sg` (security group + rules), and
  `cloudwatch` modules.
- `ec2_init/` — first-boot scripts: `init.sh` (packages), `nginx.conf`,
  `aws_logs.json` (CloudWatch agent config), and `kernal-upgrade.sh` (optional
  vulnerable kernel — see the AWS deployment guide).
- `ansible_scripts/` — playbooks run on the instance to create users/groups.
- `web/` — the Nginx landing page and error page.

## Logging

System and web logs are streamed to the `hackerbox-live-logs` CloudWatch log
group (30-day retention, set in `cloudwatch.tf`). Edit the file list in
`ec2_init/aws_logs.json` to change what is shipped. View streams in the
CloudWatch console.

## State &amp; secrets

`terraform.tfstate*` and `*.pem` are git-ignored because they contain secrets
(the generated private key lives in state). For shared/class use, switch to a
remote backend — an encrypted S3 bucket with a DynamoDB lock table — instead of
local state.
