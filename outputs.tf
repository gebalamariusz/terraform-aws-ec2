################################################################################
# Key Pair
################################################################################

output "key_pair_name" {
  description = "The name of the key pair"
  value       = var.create_key_pair ? aws_key_pair.this[0].key_name : var.key_name
}

output "key_pair_id" {
  description = "The ID of the key pair"
  value       = var.create_key_pair ? aws_key_pair.this[0].key_pair_id : null
}

output "key_pair_fingerprint" {
  description = "The MD5 public key fingerprint"
  value       = var.create_key_pair ? aws_key_pair.this[0].fingerprint : null
}

output "private_key_pem" {
  description = "The private key in PEM format (only available when generate_key_pair is true)"
  value       = var.generate_key_pair ? tls_private_key.this[0].private_key_pem : null
  sensitive   = true
}

output "private_key_openssh" {
  description = "The private key in OpenSSH format (only available when generate_key_pair is true)"
  value       = var.generate_key_pair ? tls_private_key.this[0].private_key_openssh : null
  sensitive   = true
}

output "public_key_openssh" {
  description = "The public key in OpenSSH format"
  value       = var.generate_key_pair ? tls_private_key.this[0].public_key_openssh : null
}

################################################################################
# EC2 Instances
################################################################################

output "instance_ids" {
  description = "Map of instance names to instance IDs"
  value       = { for k, v in aws_instance.this : k => v.id }
}

output "instance_arns" {
  description = "Map of instance names to instance ARNs"
  value       = { for k, v in aws_instance.this : k => v.arn }
}

output "private_ips" {
  description = "Map of instance names to private IP addresses"
  value       = { for k, v in aws_instance.this : k => v.private_ip }
}

output "public_ips" {
  description = "Map of instance names to public IP addresses (if assigned)"
  value       = { for k, v in aws_instance.this : k => v.public_ip }
}

output "private_dns" {
  description = "Map of instance names to private DNS names"
  value       = { for k, v in aws_instance.this : k => v.private_dns }
}

output "public_dns" {
  description = "Map of instance names to public DNS names (if assigned)"
  value       = { for k, v in aws_instance.this : k => v.public_dns }
}

output "availability_zones" {
  description = "Map of instance names to availability zones"
  value       = { for k, v in aws_instance.this : k => v.availability_zone }
}

output "instance_states" {
  description = "Map of instance names to instance states"
  value       = { for k, v in aws_instance.this : k => v.instance_state }
}

################################################################################
# AMI
################################################################################

output "ami_id" {
  description = "The ID of the AMI used (from data source)"
  value       = data.aws_ami.this.id
}

output "ami_name" {
  description = "The name of the AMI used (from data source)"
  value       = data.aws_ami.this.name
}

################################################################################
# Aggregated Outputs
################################################################################

output "instances" {
  description = "Map of all instance attributes"
  value = {
    for k, v in aws_instance.this : k => {
      id                = v.id
      arn               = v.arn
      private_ip        = v.private_ip
      public_ip         = v.public_ip
      private_dns       = v.private_dns
      public_dns        = v.public_dns
      availability_zone = v.availability_zone
      instance_state    = v.instance_state
      instance_type     = v.instance_type
      subnet_id         = v.subnet_id
    }
  }
}
