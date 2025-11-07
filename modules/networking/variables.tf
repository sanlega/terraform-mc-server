variable "name_prefix" {
  description = "Name prefix for networking resources"
  type        = string
  default     = null
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "public_subnet_az" {
  description = "Optional AZ for the public subnet (if not set, first AZ is used)"
  type        = string
  default     = null
}

variable "tags" {
  description = "Additional tags to apply"
  type        = map(string)
  default     = {}
}


