# Simple Example

This example demonstrates a complete working setup of the Minecraft server module with networking.

## What This Example Creates

- A VPC with public subnet and Internet Gateway
- An EC2 instance running Minecraft server
- S3 bucket for automated backups
- Security groups for Minecraft, SSH, RCON, and Web Panel
- Elastic IP (optional) for static IP address

## Quick Start

1. **Configure your variables:**

   ```bash
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars with your settings
   ```

2. **Initialize Terraform:**

   ```bash
   terraform init
   ```

3. **Review the plan:**

   ```bash
   terraform plan
   ```

4. **Deploy:**

   ```bash
   terraform apply
   ```

5. **Get connection info:**

   ```bash
   terraform output
   ```

## Configuration

Edit `terraform.tfvars` to customize:

- AWS region
- SSH key name
- Server name and passwords
- Instance type
- Backup preset
- Feature flags (RCON, Web Panel)

## Accessing Your Server

After deployment, use the outputs:

- **Minecraft**: `minecraft://<public_ip>:25565`
- **SSH**: `ssh -i ~/.ssh/mc_server.pem ec2-user@<public_ip>`
- **RCON**: Use `mcrcon` or any RCON client
- **Web Panel**: `http://<public_ip>` (if enabled)

## Cleanup

To destroy all resources:

```bash
terraform destroy
```

**Warning**: This will permanently delete all data including backups!

