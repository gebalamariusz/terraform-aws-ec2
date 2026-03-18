# AWS EC2 Terraform Module

Terraform module to create and manage AWS EC2 instances with optional key pair generation.

## Features

- Multiple EC2 instances with flexible configuration
- Key pair management (create, generate, or use existing)
- Automatic AMI lookup (Ubuntu by default)
- IMDSv2 enforced by default
- Encrypted root volumes
- User data support
- IAM instance profile support

## Usage

### Basic Example

```hcl
module "ec2" {
  source  = "gebalamariusz/ec2/aws"
  version = "1.0.0"

  name        = "my-app"
  environment = "dev"
  key_name    = "my-key"

  # Generate new key pair
  create_key_pair   = true
  generate_key_pair = true

  instances = {
    web = {
      instance_type      = "t3.micro"
      subnet_id          = "subnet-xxx"
      security_group_ids = ["sg-xxx"]
      associate_public_ip_address = true
    }
    db = {
      instance_type      = "t3.small"
      subnet_id          = "subnet-yyy"
      security_group_ids = ["sg-yyy"]
      root_volume_size   = 20
    }
  }
}

# Save private key to file
resource "local_file" "private_key" {
  content         = module.ec2.private_key_pem
  filename        = "${path.module}/my-key.pem"
  file_permission = "0600"
}
```

### With Existing Key Pair

```hcl
module "ec2" {
  source  = "gebalamariusz/ec2/aws"
  version = "1.0.0"

  name     = "my-app"
  key_name = "existing-key"

  create_key_pair = false

  instances = {
    web = {
      instance_type      = "t3.micro"
      subnet_id          = "subnet-xxx"
      security_group_ids = ["sg-xxx"]
    }
  }
}
```

### With Custom AMI

```hcl
module "ec2" {
  source  = "gebalamariusz/ec2/aws"
  version = "1.0.0"

  name     = "my-app"
  key_name = "my-key"

  create_key_pair   = true
  generate_key_pair = true

  # Amazon Linux 2023
  ami_filter_name = "al2023-ami-*-x86_64"
  ami_owners      = ["amazon"]

  instances = {
    app = {
      instance_type      = "t3.micro"
      subnet_id          = "subnet-xxx"
      security_group_ids = ["sg-xxx"]
    }
  }
}
```

### With User Data

```hcl
module "ec2" {
  source  = "gebalamariusz/ec2/aws"
  version = "1.0.0"

  name     = "web"
  key_name = "my-key"

  create_key_pair   = true
  generate_key_pair = true

  instances = {
    nginx = {
      instance_type      = "t3.micro"
      subnet_id          = "subnet-xxx"
      security_group_ids = ["sg-xxx"]
      user_data = <<-EOF
        #!/bin/bash
        apt-get update
        apt-get install -y nginx
        systemctl start nginx
      EOF
    }
  }
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.7 |
| aws | >= 5.0 |
| tls | >= 4.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Name prefix for all resources | `string` | - | yes |
| environment | Environment name (dev, staging, prod) | `string` | `""` | no |
| tags | Additional tags for all resources | `map(string)` | `{}` | no |
| key_name | Name of the key pair | `string` | - | yes |
| create_key_pair | Create a new key pair | `bool` | `true` | no |
| generate_key_pair | Generate a new RSA key pair | `bool` | `false` | no |
| public_key | Public key material (when not generating) | `string` | `""` | no |
| instances | Map of EC2 instances to create | `map(object)` | `{}` | no |
| ami_filter_name | Name filter for AMI data source | `string` | `"ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"` | no |
| ami_owners | List of AMI owners | `list(string)` | `["099720109477"]` | no |

### Instance Object

| Name | Description | Type | Default |
|------|-------------|------|---------|
| ami | AMI ID (uses data source if not provided) | `string` | `null` |
| instance_type | EC2 instance type | `string` | - |
| subnet_id | Subnet ID | `string` | - |
| security_group_ids | List of security group IDs | `list(string)` | - |
| associate_public_ip_address | Associate public IP | `bool` | `false` |
| root_volume_size | Root volume size in GB | `number` | `8` |
| root_volume_type | Root volume type | `string` | `"gp3"` |
| root_volume_encrypted | Encrypt root volume | `bool` | `true` |
| user_data | User data script | `string` | `null` |
| user_data_base64 | Base64-encoded user data | `string` | `null` |
| iam_instance_profile | IAM instance profile name | `string` | `null` |
| tags | Additional tags for this instance | `map(string)` | `{}` |

## Outputs

| Name | Description |
|------|-------------|
| key_pair_name | The name of the key pair |
| key_pair_id | The ID of the key pair |
| private_key_pem | Private key in PEM format (sensitive) |
| private_key_openssh | Private key in OpenSSH format (sensitive) |
| public_key_openssh | Public key in OpenSSH format |
| instance_ids | Map of instance names to IDs |
| instance_arns | Map of instance names to ARNs |
| private_ips | Map of instance names to private IPs |
| public_ips | Map of instance names to public IPs |
| private_dns | Map of instance names to private DNS |
| public_dns | Map of instance names to public DNS |
| availability_zones | Map of instance names to AZs |
| ami_id | AMI ID used |
| ami_name | AMI name used |
| instances | Map of all instance attributes |

## Security Scanning

Scan resources deployed by this module for security misconfigurations:

```bash
pip install cloud-audit
cloud-audit scan
```

[cloud-audit](https://github.com/gebalamariusz/cloud-audit) checks your AWS account and generates copy-paste remediation for every finding.

## Security Considerations

- IMDSv2 is enforced by default
- Root volumes are encrypted by default
- Private keys in outputs are marked as sensitive
- Store generated private keys securely (use Secrets Manager or Vault)

## License

MIT License - see [LICENSE](LICENSE) for details.
