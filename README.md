# Terraform AWS Minecraft Server

[![GitHub](https://img.shields.io/badge/GitHub-Repository-blue)](https://github.com/sanlega/terraform-mc-server)

A production-ready Terraform module for deploying a Minecraft server on AWS EC2 with automated backups, RCON support, and web-based management.

## 🚀 Features

- **Amazon Linux 2023** with Java 21 (supports latest Minecraft versions)
- **Automated S3 Backups** with configurable presets (none/basic/premium)
- **RCON Support** for remote server administration
- **Web Panel** (File Browser) for managing server files and properties
- **Elastic IP** support for static IP addresses
- **Auto-detected SSH Access** - automatically allows your current IP
- **Cost-optimized** - everything can be destroyed cleanly with `terraform destroy`
- **Production-ready** - systemd service, automatic updates, security groups

## 📋 Prerequisites

- Terraform >= 1.4.0
- AWS CLI configured with appropriate credentials
- An AWS EC2 Key Pair named `mc_server` (or customize in `terraform.tfvars`)
- AWS account with permissions to create EC2, VPC, S3, and IAM resources

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    AWS Cloud                            │
│                                                         │
│  ┌──────────────┐         ┌──────────────────┐        │
│  │   VPC        │         │   EC2 Instance   │        │
│  │              │         │  (Minecraft)     │        │
│  │  ┌────────┐  │         │  - Java 21       │        │
│  │  │ Subnet │──┼────────▶│  - Systemd       │        │
│  │  └────────┘  │         │  - RCON          │        │
│  │      │       │         │  - File Browser  │        │
│  │  ┌──▼───┐    │         └────────┬─────────┘        │
│  │  │  IGW │    │                  │                   │
│  │  └──────┘    │                  │                   │
│  └──────────────┘                  │                   │
│                                    │                   │
│                           ┌────────▼─────────┐        │
│                           │   S3 Bucket      │        │
│                           │   (Backups)      │        │
│                           └──────────────────┘        │
└─────────────────────────────────────────────────────────┘
```

## 📦 Project Structure

```
.
├── modules/
│   ├── mc_server/          # Main Minecraft server module
│   │   ├── main.tf         # EC2, S3, IAM, Security Groups
│   │   ├── variables.tf    # Module inputs
│   │   ├── outputs.tf      # Module outputs
│   │   ├── locals.tf       # Local variables and presets
│   │   ├── user_data.sh.tftpl  # Bootstrap script
│   │   ├── README.md       # Module documentation
│   │   └── BACKUP_COSTS.md # Backup cost analysis
│   └── networking/         # VPC and networking module
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
├── examples/
│   └── simple/             # Complete working example
│       ├── main.tf         # Module instantiation
│       ├── variables.tf    # Example variables
│       ├── providers.tf    # Provider configuration
│       ├── data.tf         # Data sources (IP detection)
│       ├── terraform.tfvars.example  # Configuration template
│       └── terraform.tfvars          # Your config (gitignored)
└── README.md               # This file
```

## 🚀 Quick Start

### 1. Clone and Navigate

```bash
git clone https://github.com/sanlega/terraform-mc-server.git
cd terraform-mc-server/examples/simple
```

### 2. Configure Variables

Copy the example variables file and edit it:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with your settings:

```hcl
region       = "us-east-1"
ssh_key_name = "mc_server"

server_name        = "My Minecraft Server"
rcon_password      = "your-secure-password-here"
enable_web_panel   = true
web_panel_password = "your-web-panel-password"
```

### 3. Initialize and Deploy

```bash
terraform init
terraform plan
terraform apply
```

### 4. Access Your Server

After deployment, Terraform will output:

- **Public IP**: Connect to Minecraft at `minecraft://<public_ip>:25565`
- **SSH**: `ssh -i ~/.ssh/mc_server.pem ec2-user@<public_ip>`
- **RCON**: Use `mcrcon` or any RCON client
- **Web Panel**: `https://<public_ip>` (if enabled)

## ⚙️ Configuration

### Backup Presets

Choose a backup strategy based on your needs:

| Preset | Frequency | Retention | Cost/Month* |
|--------|-----------|-----------|-------------|
| `none` | Disabled | 7 days | ~$0.00 |
| `basic` | Daily | 7 days | ~$0.25-$1.00 |
| `premium` | Hourly | 30 days | ~$5.00-$15.00 |

\* For a 5GB world. See [BACKUP_COSTS.md](modules/mc_server/BACKUP_COSTS.md) for details.

```hcl
backup_preset = "basic"  # Recommended for most users
```

### Instance Types

Recommended instance types:

| Type | RAM | Players | Cost/Month* |
|------|-----|---------|-------------|
| `t3.micro` | 1GB | 1-5 | ~$7 |
| `t3.small` | 2GB | 5-15 | ~$15 |
| `t3.medium` | 4GB | 15-30 | ~$30 |
| `t3.large` | 8GB | 30-60 | ~$60 |

\* Approximate 24/7 costs in us-east-1

```hcl
instance_type = "t3.small"  # Default
```

### Java Memory

Configure based on instance type:

```hcl
java_xms = "1G"  # Initial heap
java_xmx = "2G"  # Maximum heap (leave 1GB for OS on t3.small)
```

### RCON Configuration

Enable RCON for remote administration:

```hcl
enable_rcon   = true
rcon_port     = 25575
rcon_password = "your-secure-password"
```

Use `mcrcon` to connect:

```bash
mcrcon -H <server_ip> -P 25575 -p <password> "say Hello from RCON!"
```

### Web Panel (File Browser)

Enable web-based file management:

```hcl
enable_web_panel   = true
web_panel_port     = 443
web_panel_user     = "admin"
web_panel_password = "your-strong-password-min-12-chars"
```

Access at `https://<server_ip>` to:
- Browse server files
- Edit `server.properties`
- Upload/download world files
- View logs

## 📖 Module Usage

### Basic Example

```hcl
module "minecraft" {
  source = "../../modules/mc_server"

  vpc_id     = module.networking.vpc_id
  subnet_id  = module.networking.public_subnet_id
  ssh_key_name = "mc_server"

  instance_type = "t3.small"
  mc_version    = "latest"
  server_name   = "My Server"
  
  allowed_ssh_cidr_blocks = ["203.0.113.0/24"]
}
```

### Advanced Example

```hcl
module "minecraft" {
  source = "../../modules/mc_server"

  name_prefix = "prod-mc"
  tags = {
    Environment = "production"
    Team        = "gaming"
  }

  vpc_id     = var.vpc_id
  subnet_id  = var.subnet_id
  ssh_key_name = var.ssh_key_name

  instance_type = "t3.medium"
  use_elastic_ip = true
  root_volume_size_gb = 50

  mc_version = "1.21.1"
  server_name = "Production Server"
  java_xms = "2G"
  java_xmx = "3G"

  backup_preset = "premium"

  enable_rcon = true
  rcon_password = var.rcon_password
  allowed_rcon_cidr_blocks = [var.my_ip_cidr]

  enable_web_panel = true
  web_panel_password = var.web_panel_password
  allowed_web_panel_cidr_blocks = ["0.0.0.0/0"]
}
```

## 🔧 Management

### Connect via SSH

```bash
ssh -i ~/.ssh/mc_server.pem ec2-user@<public_ip>
```

### Server Commands

```bash
# Check server status
sudo systemctl status minecraft

# View logs
sudo journalctl -u minecraft -f

# Start/stop/restart
sudo systemctl start minecraft
sudo systemctl stop minecraft
sudo systemctl restart minecraft

# Access server console
sudo systemctl status minecraft
```

### Manual Backup

```bash
# Backup to S3 manually
aws s3 sync /home/ec2-user/minecraft s3://<bucket-name>

# Restore from S3
aws s3 sync s3://<bucket-name> /home/ec2-user/minecraft
```

### Update Minecraft Version

Edit `terraform.tfvars`:

```hcl
mc_version = "1.21.2"
```

Then apply:

```bash
terraform apply
```

The server will automatically download and use the new version on next restart.

## 💰 Cost Optimization

### Minimize Costs

1. **Use `t3.micro`** for testing (stop instance when not in use)
2. **Set `backup_preset = "none"`** for development
3. **Use Spot Instances** (manual configuration)
4. **Stop instance** when not playing (saves ~70% of compute costs)

### Estimated Monthly Costs

For a `t3.small` instance running 24/7:

| Component | Cost |
|-----------|------|
| EC2 (t3.small) | ~$15 |
| EBS (20GB gp3) | ~$1.60 |
| S3 Backups (basic) | ~$0.50 |
| Elastic IP (if used) | ~$0.00* |
| **Total** | **~$17/month** |

\* Free if attached to running instance

See [BACKUP_COSTS.md](modules/mc_server/BACKUP_COSTS.md) for detailed backup cost analysis.

## 🔒 Security

### Best Practices

1. **Change default passwords** in `terraform.tfvars`
2. **Restrict SSH access** to your IP (auto-configured in example)
3. **Use strong RCON passwords** (12+ characters)
4. **Enable web panel only if needed** and use HTTPS
5. **Regular updates**: Instance auto-updates via `dnf-automatic`
6. **Monitor security groups**: Only open necessary ports

### Ports

| Port | Service | Default Access |
|------|---------|----------------|
| 22 | SSH | Your IP only |
| 25565 | Minecraft | 0.0.0.0/0 |
| 25575 | RCON | Your IP only (if enabled) |
| 443 | Web Panel | 0.0.0.0/0 (if enabled) |

## 🗑️ Cleanup

To destroy all resources and avoid charges:

```bash
terraform destroy
```

This will:
- Terminate the EC2 instance
- Delete the S3 bucket and all backups
- Remove security groups
- Release Elastic IP (if used)
- Clean up all networking resources

**Note**: All data will be permanently deleted. Ensure you have backups if needed.

## 📚 Documentation

- [Module README](modules/mc_server/README.md) - Detailed module documentation
- [Backup Costs](modules/mc_server/BACKUP_COSTS.md) - S3 backup cost analysis
- [Networking Module](modules/networking/) - VPC and subnet configuration

## 🐛 Troubleshooting

### Server won't start

```bash
# Check cloud-init logs
sudo cat /var/log/cloud-init-output.log

# Check Minecraft service
sudo journalctl -u minecraft -n 100

# Verify Java version
java -version  # Should be 21
```

### Can't connect to server

1. Check security group allows your IP
2. Verify instance is running: `terraform output public_ip`
3. Test port: `telnet <ip> 25565`
4. Check firewall: `sudo iptables -L`

### Backup issues

```bash
# Check IAM role permissions
aws sts get-caller-identity

# Test S3 access
aws s3 ls s3://<bucket-name>

# Check cron job
sudo cat /etc/cron.d/minecraft
```

## 🤝 Contributing

Contributions welcome! Please:

1. Fork the [repository](https://github.com/sanlega/terraform-mc-server)
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## 📝 License

This project is provided as-is for educational and personal use.

## 🙏 Acknowledgments

- User data script adapted from [darrelldavis/terraform-aws-minecraft](https://github.com/darrelldavis/terraform-aws-minecraft)
- Minecraft server JAR downloaded from [Mojang's version manifest API](https://launchermeta.mojang.com/mc/game/version_manifest.json)

## 📞 Support

For issues and questions:
- Open an issue on [GitHub](https://github.com/sanlega/terraform-mc-server/issues)
- Check existing issues for solutions
- Review the module documentation

---

**Happy Mining! ⛏️**

