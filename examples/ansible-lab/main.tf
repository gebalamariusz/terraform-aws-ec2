# ------------------------------------------------------------------------------
# ANSIBLE LAB ENVIRONMENT
# ------------------------------------------------------------------------------
# This example creates a complete lab environment for learning Ansible:
# - VPC with public subnet
# - Security group allowing SSH
# - 2 EC2 instances (web + db) with Elastic IPs
# - Auto-generated SSH key pair
#
# Usage:
#   terraform init
#   terraform apply
#   ssh -i mgebala.pem ubuntu@<public_ip>
# ------------------------------------------------------------------------------

terraform {
  required_version = ">= 1.7"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
    local = {
      source  = "hashicorp/local"
      version = ">= 2.0"
    }
  }
}

provider "aws" {
  region = var.region
}

# ------------------------------------------------------------------------------
# VARIABLES
# ------------------------------------------------------------------------------

variable "region" {
  description = "AWS region"
  type        = string
  default     = "eu-central-1"
}

variable "name" {
  description = "Name prefix for all resources"
  type        = string
  default     = "ansible-lab"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

# ------------------------------------------------------------------------------
# VPC
# ------------------------------------------------------------------------------

module "vpc" {
  source = "gebalamariusz/vpc/aws"

  name        = var.name
  environment = var.environment
  cidr_block  = "10.0.0.0/16"

  create_igw           = true
  enable_dns_hostnames = true
  enable_dns_support   = true
}

# ------------------------------------------------------------------------------
# SUBNETS
# ------------------------------------------------------------------------------

module "subnets" {
  source = "gebalamariusz/subnets/aws"

  name                = var.name
  environment         = var.environment
  vpc_id              = module.vpc.vpc_id
  internet_gateway_id = module.vpc.internet_gateway_id

  subnets = {
    "10.0.1.0/24" = {
      availability_zone = "${var.region}a"
      tier              = "public"
      public            = true
    }
    "10.0.2.0/24" = {
      availability_zone = "${var.region}b"
      tier              = "public"
      public            = true
    }
  }
}

# ------------------------------------------------------------------------------
# SECURITY GROUP
# ------------------------------------------------------------------------------

module "security_group" {
  source = "gebalamariusz/security-group/aws"

  name        = var.name
  environment = var.environment
  vpc_id      = module.vpc.vpc_id

  security_groups = {
    ansible = {
      description = "Security group for Ansible lab instances"
      tier        = "public"

      ingress = {
        ssh = {
          port        = 22
          protocol    = "tcp"
          cidr_blocks = ["0.0.0.0/0"] # Restrict to your IP in production!
          description = "SSH access"
        }
        http = {
          port        = 80
          protocol    = "tcp"
          cidr_blocks = ["0.0.0.0/0"]
          description = "HTTP access"
        }
        https = {
          port        = 443
          protocol    = "tcp"
          cidr_blocks = ["0.0.0.0/0"]
          description = "HTTPS access"
        }
      }

      egress = {
        all = {
          port        = -1
          protocol    = "-1"
          cidr_blocks = ["0.0.0.0/0"]
          description = "Allow all outbound"
        }
      }
    }
  }
}

# ------------------------------------------------------------------------------
# EC2 INSTANCES
# ------------------------------------------------------------------------------

module "ec2" {
  source = "../../"

  name        = var.name
  environment = var.environment
  key_name    = "mgebala"

  create_key_pair   = true
  generate_key_pair = true

  # Ubuntu 24.04 LTS
  ami_filter_name = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
  ami_owners      = ["099720109477"]

  instances = {
    web = {
      instance_type               = "t2.micro"
      subnet_id                   = module.subnets.subnet_ids_by_tier["public"][0]
      security_group_ids          = [module.security_group.security_group_ids["ansible"]]
      associate_public_ip_address = true
      root_volume_size            = 8

      tags = {
        Role = "web"
      }
    }
    db = {
      instance_type               = "t2.micro"
      subnet_id                   = module.subnets.subnet_ids_by_tier["public"][1]
      security_group_ids          = [module.security_group.security_group_ids["ansible"]]
      associate_public_ip_address = true
      root_volume_size            = 8

      tags = {
        Role = "database"
      }
    }
  }
}

# ------------------------------------------------------------------------------
# ELASTIC IPs (Optional - for stable public IPs)
# ------------------------------------------------------------------------------

module "eip" {
  source = "gebalamariusz/eip/aws"

  name        = var.name
  environment = var.environment

  eips = {
    web = {
      instance_id = module.ec2.instance_ids["web"]
    }
    db = {
      instance_id = module.ec2.instance_ids["db"]
    }
  }
}

# ------------------------------------------------------------------------------
# SAVE PRIVATE KEY TO FILE
# ------------------------------------------------------------------------------

resource "local_file" "private_key" {
  content         = module.ec2.private_key_pem
  filename        = "${path.module}/mgebala.pem"
  file_permission = "0600"
}

# ------------------------------------------------------------------------------
# GENERATE ANSIBLE INVENTORY
# ------------------------------------------------------------------------------

resource "local_file" "ansible_inventory" {
  content = <<-EOT
    [web]
    web ansible_host=${module.eip.public_ips["web"]} ansible_user=ubuntu

    [db]
    db ansible_host=${module.eip.public_ips["db"]} ansible_user=ubuntu

    [all:vars]
    ansible_ssh_private_key_file=./mgebala.pem
    ansible_ssh_common_args='-o StrictHostKeyChecking=no'
  EOT

  filename = "${path.module}/inventory.ini"
}

# ------------------------------------------------------------------------------
# OUTPUTS
# ------------------------------------------------------------------------------

output "web_public_ip" {
  description = "Public IP of web instance"
  value       = module.eip.public_ips["web"]
}

output "db_public_ip" {
  description = "Public IP of db instance"
  value       = module.eip.public_ips["db"]
}

output "ssh_command_web" {
  description = "SSH command for web instance"
  value       = "ssh -i mgebala.pem ubuntu@${module.eip.public_ips["web"]}"
}

output "ssh_command_db" {
  description = "SSH command for db instance"
  value       = "ssh -i mgebala.pem ubuntu@${module.eip.public_ips["db"]}"
}

output "ansible_ping_command" {
  description = "Ansible ping command to test connectivity"
  value       = "ansible -i inventory.ini all -m ping"
}

output "private_key_file" {
  description = "Path to private key file"
  value       = local_file.private_key.filename
}

output "inventory_file" {
  description = "Path to Ansible inventory file"
  value       = local_file.ansible_inventory.filename
}
