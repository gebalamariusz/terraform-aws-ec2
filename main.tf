# ------------------------------------------------------------------------------
# LOCAL VALUES
# ------------------------------------------------------------------------------

locals {
  # Build resource name prefix
  name_prefix = var.environment != "" && var.name != "" ? "${var.name}-${var.environment}" : var.name != "" ? var.name : var.environment

  # Common tags for all resources
  common_tags = merge(
    var.tags,
    {
      ManagedBy = "terraform"
      Module    = "terraform-aws-ec2"
    }
  )
}

# ------------------------------------------------------------------------------
# AMI DATA SOURCE
# ------------------------------------------------------------------------------

data "aws_ami" "this" {
  most_recent = true
  owners      = var.ami_owners

  filter {
    name   = "name"
    values = [var.ami_filter_name]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

# ------------------------------------------------------------------------------
# KEY PAIR
# ------------------------------------------------------------------------------

# Generate RSA key if requested
resource "tls_private_key" "this" {
  count = var.create_key_pair && var.generate_key_pair ? 1 : 0

  algorithm = "RSA"
  rsa_bits  = 4096
}

# Create key pair
resource "aws_key_pair" "this" {
  count = var.create_key_pair ? 1 : 0

  key_name   = var.key_name
  public_key = var.generate_key_pair ? tls_private_key.this[0].public_key_openssh : var.public_key

  tags = merge(
    local.common_tags,
    {
      Name = var.key_name
    }
  )
}

# ------------------------------------------------------------------------------
# EC2 INSTANCES
# ------------------------------------------------------------------------------

resource "aws_instance" "this" {
  for_each = var.instances

  ami                         = each.value.ami != null ? each.value.ami : data.aws_ami.this.id
  instance_type               = each.value.instance_type
  subnet_id                   = each.value.subnet_id
  vpc_security_group_ids      = each.value.security_group_ids
  associate_public_ip_address = each.value.associate_public_ip_address
  key_name                    = var.create_key_pair ? aws_key_pair.this[0].key_name : var.key_name
  iam_instance_profile        = each.value.iam_instance_profile
  user_data                   = each.value.user_data
  user_data_base64            = each.value.user_data_base64

  root_block_device {
    volume_size           = each.value.root_volume_size
    volume_type           = each.value.root_volume_type
    encrypted             = each.value.root_volume_encrypted
    delete_on_termination = true
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required" # IMDSv2
    http_put_response_hop_limit = 1
    instance_metadata_tags      = "enabled"
  }

  tags = merge(
    local.common_tags,
    {
      Name = local.name_prefix != "" ? "${local.name_prefix}-${each.key}" : each.key
    },
    each.value.tags
  )

  volume_tags = merge(
    local.common_tags,
    {
      Name = local.name_prefix != "" ? "${local.name_prefix}-${each.key}-root" : "${each.key}-root"
    }
  )

  lifecycle {
    ignore_changes = [ami] # Prevent recreation on AMI updates
  }
}
