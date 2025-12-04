################################################################################
# General
################################################################################

variable "name" {
  description = "Name prefix for all resources"
  type        = string
}

variable "environment" {
  description = "Environment name (e.g., dev, staging, prod). Optional - used in resource naming if provided."
  type        = string
  default     = ""
}

variable "tags" {
  description = "Additional tags for all resources"
  type        = map(string)
  default     = {}
}

################################################################################
# Key Pair
################################################################################

variable "create_key_pair" {
  description = "Create a new key pair. If false, key_name must reference an existing key pair."
  type        = bool
  default     = true
}

variable "key_name" {
  description = "Name of the key pair. Used for both creating new and referencing existing key pairs."
  type        = string
}

variable "public_key" {
  description = "Public key material for the key pair. Required when create_key_pair is true and generate_key_pair is false."
  type        = string
  default     = ""
}

variable "generate_key_pair" {
  description = "Generate a new RSA key pair. The private key will be available in outputs (handle with care!)."
  type        = bool
  default     = false
}

################################################################################
# EC2 Instances
################################################################################

variable "instances" {
  description = <<-EOT
    Map of EC2 instances to create. Each instance can have:
    - ami: AMI ID (optional, uses data source if not provided)
    - instance_type: EC2 instance type
    - subnet_id: Subnet ID to launch the instance in
    - security_group_ids: List of security group IDs
    - associate_public_ip_address: Whether to associate a public IP (default: false)
    - root_volume_size: Root volume size in GB (default: 8)
    - root_volume_type: Root volume type (default: gp3)
    - user_data: User data script (optional)
    - iam_instance_profile: IAM instance profile name (optional)
  EOT
  type = map(object({
    ami                         = optional(string)
    instance_type               = string
    subnet_id                   = string
    security_group_ids          = list(string)
    associate_public_ip_address = optional(bool, false)
    root_volume_size            = optional(number, 8)
    root_volume_type            = optional(string, "gp3")
    root_volume_encrypted       = optional(bool, true)
    user_data                   = optional(string)
    user_data_base64            = optional(string)
    iam_instance_profile        = optional(string)
    tags                        = optional(map(string), {})
  }))
  default = {}

  validation {
    condition = alltrue([
      for name, instance in var.instances :
      contains(["gp2", "gp3", "io1", "io2", "st1", "sc1", "standard"], instance.root_volume_type)
    ])
    error_message = "Root volume type must be one of: gp2, gp3, io1, io2, st1, sc1, standard."
  }
}

################################################################################
# AMI Data Source
################################################################################

variable "ami_filter_name" {
  description = "Name filter for AMI data source (e.g., 'ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*')"
  type        = string
  default     = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
}

variable "ami_owners" {
  description = "List of AMI owners for the data source filter"
  type        = list(string)
  default     = ["099720109477"] # Canonical (Ubuntu)
}
