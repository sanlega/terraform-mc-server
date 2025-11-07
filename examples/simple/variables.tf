variable "region" {
  description = "AWS region"
  type        = string
  default     = "eu-south-2"
}

variable "ssh_key_name" {
  description = "SSH key pair name"
  type        = string
  default     = "mc_server"
}

# Networking
variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidr" {
  description = "Public subnet CIDR"
  type        = string
  default     = "10.0.1.0/24"
}

# Instance configuration
variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.small"
}

variable "use_elastic_ip" {
  description = "Use Elastic IP for static IP"
  type        = bool
  default     = true
}

variable "root_volume_size_gb" {
  description = "Root volume size in GB"
  type        = number
  default     = 20
}

# Minecraft configuration
variable "mc_version" {
  description = "Minecraft version (e.g., 'latest', '1.20.4')"
  type        = string
  default     = "latest"
}

variable "server_name" {
  description = "Server name shown in Minecraft server list"
  type        = string
  default     = "My Minecraft Server"
}

variable "java_xms" {
  description = "Java minimum memory"
  type        = string
  default     = "1G"
}

variable "java_xmx" {
  description = "Java maximum memory"
  type        = string
  default     = "2G"
}

# Backups
variable "backup_preset" {
  description = "Backup preset: none, basic (daily), or premium (hourly)"
  type        = string
  default     = "basic"
}

# RCON
variable "enable_rcon" {
  description = "Enable RCON for remote administration"
  type        = bool
  default     = true
}

variable "rcon_password" {
  description = "RCON password"
  type        = string
  default     = "changeme123"
  sensitive   = true
}

# Tagging
variable "name_prefix" {
  description = "Name prefix for resources"
  type        = string
  default     = "mc-test"
}

variable "environment" {
  description = "Environment tag"
  type        = string
  default     = "test"
}

# Web Panel
variable "enable_web_panel" {
  description = "Enable web panel for server management"
  type        = bool
  default     = false
}

variable "web_panel_password" {
  description = "Web panel admin password (min 12 characters)"
  type        = string
  default     = "AdminPassword123"
  sensitive   = true
  
  validation {
    condition     = var.web_panel_password == null || length(var.web_panel_password) >= 12
    error_message = "web_panel_password must be at least 12 characters long."
  }
}

