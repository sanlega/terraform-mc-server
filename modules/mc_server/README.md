# Terraform Module: Minecraft Server on AWS

This module launches a production-ready Minecraft server on EC2 (Amazon Linux 2023), creates an S3 bucket for automated backups, and configures the instance via user data with systemd service management.

## Key Features

- **Amazon Linux 2023** AMI with Java 21 (Corretto) - supports latest Minecraft versions
- **Automated S3 Backups** with configurable presets (none/basic/premium)
- **RCON Support** for remote server administration
- **Web Panel** (File Browser) for managing server files via web interface
- **Elastic IP** support for static IP addresses
- **Security Groups** with CIDR-based access controls
- **IAM Role** with least-privilege S3 access
- **Systemd Service** for reliable server management
- **Auto-updates** via dnf-automatic

User data script adapted from [darrelldavis/terraform-aws-minecraft](https://github.com/darrelldavis/terraform-aws-minecraft) and updated for Amazon Linux 2023 and Java 21.

## Inputs

### Required Variables

| Name | Description | Type |
|------|-------------|------|
| `vpc_id` | VPC ID where the server will run | `string` |
| `subnet_id` | Subnet ID for the EC2 instance | `string` |
| `ssh_key_name` | Name of an existing EC2 Key Pair for SSH access | `string` |
| `allowed_ssh_cidr_blocks` | CIDR blocks allowed to access SSH | `list(string)` |

### Optional Variables

#### Networking & Access

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `allowed_minecraft_cidr_blocks` | CIDR blocks allowed to access Minecraft (port 25565) | `list(string)` | `["0.0.0.0/0"]` |
| `associate_public_ip` | Associate a public IP to the instance | `bool` | `true` |
| `use_elastic_ip` | Use Elastic IP for static IP address | `bool` | `false` |
| `enable_ipv6` | Allow IPv6 egress | `bool` | `false` |

#### Instance Configuration

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `instance_type` | EC2 instance type | `string` | `"t3.small"` |
| `root_volume_size_gb` | Root EBS volume size in GB | `number` | `16` |
| `root_volume_type` | Root EBS volume type | `string` | `"gp3"` |
| `enable_termination_protection` | Enable API termination protection | `bool` | `false` |

#### Minecraft Configuration

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `mc_version` | Minecraft version or `"latest"` | `string` | `"latest"` |
| `mc_type` | Release type: `"release"` or `"snapshot"` | `string` | `"release"` |
| `mc_root` | Filesystem root for Minecraft files | `string` | `"/home/ec2-user/minecraft"` |
| `server_name` | Server name/MOTD displayed in server list | `string` | `null` |
| `java_xms` | Java initial heap size (e.g., `"1G"`) | `string` | `"1G"` |
| `java_xmx` | Java maximum heap size (e.g., `"2G"`) | `string` | `"2G"` |

#### RCON Configuration

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `enable_rcon` | Enable RCON access | `bool` | `false` |
| `rcon_port` | RCON port | `number` | `25575` |
| `rcon_password` | RCON password (required if `enable_rcon=true`) | `string` (sensitive) | `null` |
| `allowed_rcon_cidr_blocks` | CIDR blocks allowed to access RCON | `list(string)` | `[]` |

#### Backup Configuration

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `backup_preset` | Backup strategy: `"none"`, `"basic"`, or `"premium"` | `string` | `"basic"` |
| `mc_backup_freq_minutes` | Override backup frequency (minutes, 0 to disable) | `number` | `null` |
| `bucket_name_prefix` | S3 bucket name prefix | `string` | `null` |
| `bucket_lifecycle_days` | Override retention period (days) | `number` | `null` |

**Backup Presets:**
- **`none`**: No automatic backups (0 cron jobs, 7d lifecycle for manual uploads)
- **`basic`**: Daily backups (every 24h, 7 days retention) - **Recommended for most users**
- **`premium`**: Hourly backups (every 60 min, 30 days retention)

See [BACKUP_COSTS.md](BACKUP_COSTS.md) for detailed cost analysis.

#### Web Panel Configuration

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `enable_web_panel` | Install File Browser web panel | `bool` | `false` |
| `web_panel_port` | Web panel port | `number` | `80` |
| `web_panel_user` | Web panel admin username | `string` | `"admin"` |
| `web_panel_password` | Web panel admin password (min 12 chars) | `string` (sensitive) | `null` |
| `allowed_web_panel_cidr_blocks` | CIDR blocks allowed to access web panel | `list(string)` | `[]` |

#### General

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `name_prefix` | Optional name prefix for resources | `string` | `null` |
| `tags` | Additional tags to apply to resources | `map(string)` | `{}` |

## Outputs

| Name | Description |
|------|-------------|
| `instance_id` | ID of the Minecraft EC2 instance |
| `public_ip` | Public IP of the Minecraft server (Elastic IP if enabled) |
| `public_dns` | Public DNS of the Minecraft server |
| `elastic_ip` | Elastic IP address (if enabled, otherwise `null`) |
| `security_group_id` | Security Group ID |
| `s3_bucket_name` | Name of the S3 backups bucket |
| `rcon_enabled` | Whether RCON is enabled |
| `rcon_port` | RCON port (if enabled, otherwise `null`) |
| `web_panel_url` | Web panel URL (if enabled, otherwise `null`) |
| `web_panel_user` | Web panel admin username (if enabled, otherwise `null`) |

## Usage Example

```hcl
module "minecraft" {
  source = "../../modules/mc_server"

  vpc_id     = module.networking.vpc_id
  subnet_id  = module.networking.public_subnet_id
  ssh_key_name = "mc_server"

  instance_type = "t3.small"
  use_elastic_ip = true

  mc_version = "latest"
  server_name = "My Server"
  java_xms = "1G"
  java_xmx = "2G"

  allowed_ssh_cidr_blocks = ["203.0.113.0/24"]
  allowed_minecraft_cidr_blocks = ["0.0.0.0/0"]

  backup_preset = "basic"

  enable_rcon = true
  rcon_password = var.rcon_password
  allowed_rcon_cidr_blocks = ["203.0.113.0/24"]

  enable_web_panel = true
  web_panel_password = var.web_panel_password
  allowed_web_panel_cidr_blocks = ["0.0.0.0/0"]

  tags = {
    Environment = "production"
  }
}
```

## Notes

- The S3 bucket uses `force_destroy = true` so `terraform destroy` will clean it fully
- Ensure your subnet has Internet access (IGW/NAT) for public server access
- Elastic IP is free when attached to a running instance
- Web panel password must be at least 12 characters
- RCON password is required if `enable_rcon = true`
- Java 21 supports all Minecraft versions 1.17+


