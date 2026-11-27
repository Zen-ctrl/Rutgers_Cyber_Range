env            = "live"
Owner          = "Rutgers-ADM"
Project        = "hackerbox"
main_region    = "us-east-1"

# VPC Configs
vpc_cidr                    = "10.10.0.0/16"
public_cidr_blocks          = ["10.10.0.0/24", "10.10.1.0/24"]
public_availability_zones   = [ "us-east-1a", "us-east-1b"]
# private_cidr_blocks         = ["10.10.2.0/24", "10.10.3.0/24"]
# private_availability_zones  = [ "us-east-1a", "us-east-1b"]

# Access control
# SECURITY: replace with your own public IP as a /32 (e.g. "203.0.113.5/32").
# Leaving this as 0.0.0.0/0 exposes SSH on an intentionally vulnerable host to
# the entire internet. Find your IP with: curl -s https://checkip.amazonaws.com
admin_cidr        = "0.0.0.0/0"

# Labs
# Set true to auto-deploy the kernel-independent privesc labs (01-05) onto the
# instance. Leave false unless this is an isolated training account with
# admin_cidr locked to your own IP.
deploy_labs       = false

# EC2
# NOTE: AMI IDs are region-specific. This ID is for us-east-1. If you change
# main_region, update this to a matching Ubuntu AMI for that region.
ec2-ami           = "ami-0b0ea68c435eb488d"
ec2-instance_type = "t3a.small"
ec2-volume_size   = 40
