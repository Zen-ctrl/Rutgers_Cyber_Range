variable "Project" {
  description = "Name of the project"
  type = string
  default = ""
}

variable "env" {
  description = "Environment"
  type = string
  default = ""
}

variable "Owner" {
  description = "Owner this project"
  type = string
  default = ""
}

variable "main_region" {
  description = "Main region"
  type = string
  default = ""
}

variable "vpc_cidr" {
  description = "VPC CIDR"
  type = string
  default = ""
}

variable "public_cidr_blocks" {
  description = "Public Subnet CIDR blocks"
  type = list
  default = null
}

variable "public_availability_zones" {
  description = "Public Subnet AZs"
  type = list
  default = null
}

variable "private_cidr_blocks" {
  description = "Private Subnet CIDR blocks"
  type = list
  default = null
}

variable "private_availability_zones" {
  description = "Private Subnet AZs"
  type = list
  default = null
}

variable "admin_cidr" {
  description = "CIDR allowed to reach SSH (port 22) on the range host. SECURITY: set this to your own IP (e.g. 203.0.113.5/32), not 0.0.0.0/0. The range host is intentionally vulnerable; exposing SSH to the whole internet will get it compromised."
  type = string
  default = "0.0.0.0/0"
}

variable "ec2-ami" {
  description = "AMI ID of Instance"
  type = string
  default = null
}

variable "ec2-instance_type" {
  description = "Instance type of Instance"
  type = string
  default = null
}

variable "ec2-volume_size" {
  description = "Volume size of Instance root block"
  type = number
  default = null
}
