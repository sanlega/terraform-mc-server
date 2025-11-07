# Terraform Module: Networking

A simple networking module that creates a VPC with a public subnet, Internet Gateway, and route table for hosting a Minecraft server.

## Features

- VPC with DNS support enabled
- Public subnet with auto-assign public IP
- Internet Gateway for internet access
- Route table with default route to IGW
- Configurable CIDR blocks

## Inputs

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `name_prefix` | Name prefix for resources | `string` | `null` |
| `vpc_cidr` | CIDR block for the VPC | `string` | `"10.0.0.0/16"` |
| `public_subnet_cidr` | CIDR block for the public subnet | `string` | `"10.0.1.0/24"` |
| `public_subnet_az` | Availability Zone for the public subnet | `string` | `null` (first available) |
| `tags` | Additional tags to apply | `map(string)` | `{}` |

## Outputs

| Name | Description |
|------|-------------|
| `vpc_id` | ID of the created VPC |
| `public_subnet_id` | ID of the public subnet |
| `internet_gateway_id` | ID of the Internet Gateway |
| `public_route_table_id` | ID of the public route table |

## Usage Example

```hcl
module "networking" {
  source = "../../modules/networking"

  name_prefix        = "mc"
  vpc_cidr           = "10.0.0.0/16"
  public_subnet_cidr = "10.0.1.0/24"

  tags = {
    Environment = "production"
  }
}
```

