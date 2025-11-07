variable "vpc_id" {
  description = "VPC ID where the server will run"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID for the EC2 instance"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.small"
}

variable "ssh_key_name" {
  description = "Name of an existing EC2 Key Pair for SSH access"
  type        = string
}

variable "allowed_minecraft_cidr_blocks" {
  description = "CIDR blocks allowed to access Minecraft TCP port 25565"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "allowed_ssh_cidr_blocks" {
  description = "CIDR blocks allowed to access SSH"
  type        = list(string)
}

variable "enable_rcon" {
  description = "Enable RCON access (requires rcon_password)"
  type        = bool
  default     = false
}

variable "rcon_port" {
  description = "RCON port (default 25575)"
  type        = number
  default     = 25575
}

variable "rcon_password" {
  description = "RCON password for remote administration (required if enable_rcon=true)"
  type        = string
  default     = null
  sensitive   = true
}

variable "allowed_rcon_cidr_blocks" {
  description = "CIDR blocks allowed to access RCON (only used if enable_rcon=true)"
  type        = list(string)
  default     = []
}

variable "root_volume_size_gb" {
  description = "Root EBS volume size in GB"
  type        = number
  default     = 16
}

variable "root_volume_type" {
  description = "Root EBS volume type"
  type        = string
  default     = "gp3"
}

variable "enable_termination_protection" {
  description = "If true, enable API termination protection"
  type        = bool
  default     = false
}

variable "enable_ipv6" {
  description = "If true, allow IPv6 egress"
  type        = bool
  default     = false
}

variable "associate_public_ip" {
  description = "Associate a public IP to the instance"
  type        = bool
  default     = true
}

variable "use_elastic_ip" {
  description = "Use Elastic IP for static IP address (free when instance running, destroyed with terraform destroy)"
  type        = bool
  default     = false
}

variable "mc_version" {
  description = "Minecraft version or 'latest'"
  type        = string
  default     = "latest"
}

variable "mc_type" {
  description = "Minecraft release type (release or snapshot)"
  type        = string
  default     = "release"
  validation {
    condition     = contains(["release", "snapshot"], var.mc_type)
    error_message = "mc_type must be 'release' or 'snapshot'."
  }
}

variable "mc_root" {
  description = "Filesystem root for Minecraft server files"
  type        = string
  default     = "/home/ec2-user/minecraft"
}

variable "server_name" {
  description = "Optional: Server name/MOTD displayed in Minecraft server list"
  type        = string
  default     = null
}

variable "java_xms" {
  description = "Java -Xms memory (e.g., 1G)"
  type        = string
  default     = "1G"
}

variable "java_xmx" {
  description = "Java -Xmx memory (e.g., 2G)"
  type        = string
  default     = "2G"
}

variable "backup_preset" {
  description = "Backup configuration preset: 'none' (no backups), 'basic' (daily, 7d retention), 'premium' (hourly, 30d retention)"
  type        = string
  default     = "basic"
  validation {
    condition     = contains(["none", "basic", "premium"], var.backup_preset)
    error_message = "backup_preset must be 'none', 'basic', or 'premium'."
  }
}

variable "mc_backup_freq_minutes" {
  description = "How often to sync to S3 (minutes). Overrides backup_preset if set explicitly. Set to 0 to disable cron."
  type        = number
  default     = null
}

variable "bucket_name_prefix" {
  description = "Optional S3 bucket name prefix; defaults to 'mc-backups'"
  type        = string
  default     = null
}

variable "bucket_lifecycle_days" {
  description = "Expire old backup objects after N days. Overrides backup_preset if set explicitly."
  type        = number
  default     = null
}

variable "name_prefix" {
  description = "Optional name prefix for resources"
  type        = string
  default     = null
}

variable "tags" {
  description = "Additional tags to apply to resources"
  type        = map(string)
  default     = {}
}

# Web Panel
variable "enable_web_panel" {
  description = "Install Crafty Controller web panel for server management"
  type        = bool
  default     = false
}

variable "web_panel_port" {
  description = "Port for web panel (default 80 for HTTP)"
  type        = number
  default     = 80
}

variable "web_panel_user" {
  description = "Web panel admin username"
  type        = string
  default     = "admin"
}

variable "web_panel_password" {
  description = "Web panel admin password"
  type        = string
  default     = null
  sensitive   = true
}

variable "allowed_web_panel_cidr_blocks" {
  description = "CIDR blocks allowed to access web panel"
  type        = list(string)
  default     = []
}


