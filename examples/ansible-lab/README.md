# Ansible Lab Example

This example creates a complete lab environment for learning Ansible using HAIT Terraform modules.

## What's Created

- **VPC** with DNS support and Internet Gateway
- **Public subnets** in 2 availability zones
- **Security group** allowing SSH, HTTP, HTTPS
- **2 EC2 instances** (web + db) running Ubuntu 24.04
- **Elastic IPs** for stable public addresses
- **SSH key pair** (auto-generated)
- **Ansible inventory file** (auto-generated)

## Architecture

```
┌─────────────────────────────────────────────────────┐
│                      VPC                            │
│                  10.0.0.0/16                        │
│                                                     │
│  ┌─────────────────┐    ┌─────────────────┐        │
│  │  Public Subnet  │    │  Public Subnet  │        │
│  │   10.0.1.0/24   │    │   10.0.2.0/24   │        │
│  │    eu-central-1a │    │    eu-central-1b │        │
│  │                 │    │                 │        │
│  │    ┌───────┐    │    │    ┌───────┐    │        │
│  │    │  web  │    │    │    │  db   │    │        │
│  │    │t2.micro│   │    │    │t2.micro│   │        │
│  │    └───┬───┘    │    │    └───┬───┘    │        │
│  │        │        │    │        │        │        │
│  └────────┼────────┘    └────────┼────────┘        │
│           │                      │                 │
│      ┌────┴────┐            ┌────┴────┐            │
│      │   EIP   │            │   EIP   │            │
│      └────┬────┘            └────┬────┘            │
│           │                      │                 │
└───────────┼──────────────────────┼─────────────────┘
            │                      │
       Internet Gateway
            │
        Internet
```

## Prerequisites

- AWS CLI configured with credentials
- Terraform >= 1.7
- Ansible installed on your local machine (or WSL)

## Usage

### 1. Deploy Infrastructure

```bash
cd examples/ansible-lab
terraform init
terraform apply
```

### 2. Test SSH Connection

```bash
# Use the output from terraform
ssh -i mgebala.pem ubuntu@<web_public_ip>
```

### 3. Test Ansible Connectivity

```bash
# From WSL or Linux
ansible -i inventory.ini all -m ping
```

Expected output:
```
web | SUCCESS => {
    "changed": false,
    "ping": "pong"
}
db | SUCCESS => {
    "changed": false,
    "ping": "pong"
}
```

### 4. Run Your First Playbook

Create `test.yml`:
```yaml
---
- hosts: all
  become: yes
  tasks:
    - name: Update apt cache
      apt:
        update_cache: yes

    - name: Install htop
      apt:
        name: htop
        state: present
```

Run it:
```bash
ansible-playbook -i inventory.ini test.yml
```

## Files Generated

| File | Description |
|------|-------------|
| `mgebala.pem` | SSH private key |
| `inventory.ini` | Ansible inventory |

## Cleanup

```bash
terraform destroy
```

## Cost Estimate

- 2x t2.micro instances: Free tier eligible (750 hours/month)
- 2x Elastic IPs: Free when attached to running instances
- VPC, Subnets, Security Groups: Free

**Total: ~$0/month** (within Free Tier limits)

## Security Notes

- The security group allows SSH from `0.0.0.0/0` - restrict to your IP in production
- Private key is stored locally - keep it secure
- For production, use AWS Secrets Manager or HashiCorp Vault

## Next Steps

1. Complete the Ansible learning plan: `C:\Users\Mariusz\Documents\Company\ansible\learn.md`
2. Try installing Nginx on the web server
3. Try installing PostgreSQL on the db server
4. Practice with roles, handlers, and templates
