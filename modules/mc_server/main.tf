terraform {
  required_version = ">= 1.4.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.5"
    }
  }
}
resource "random_string" "bucket_suffix" {
  length  = 6
  upper   = false
  numeric = true
  special = false
}

resource "aws_s3_bucket" "backups" {
  bucket        = lower(replace("${coalesce(var.bucket_name_prefix, "mc-backups")}-${random_string.bucket_suffix.result}", "/[^a-zA-Z0-9.-]/", "-"))
  force_destroy = true
  tags          = local.tags
}

resource "aws_s3_bucket_public_access_block" "backups" {
  bucket                  = aws_s3_bucket.backups.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "backups" {
  bucket = aws_s3_bucket.backups.id
  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

resource "aws_s3_bucket_acl" "backups" {
  bucket = aws_s3_bucket.backups.id
  acl    = "private"
  depends_on = [
    aws_s3_bucket_ownership_controls.backups
  ]
}

resource "aws_s3_bucket_lifecycle_configuration" "backups" {
  bucket = aws_s3_bucket.backups.id
  rule {
    id     = "expire-old-backups"
    status = "Enabled"
    expiration {
      days = local.effective_lifecycle_days
    }
  }
}

data "aws_iam_policy_document" "assume_role" {
  statement {
    effect = "Allow"
    actions = [
      "sts:AssumeRole"
    ]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "mc" {
  name               = "${local.name_prefix}-role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
  tags               = local.tags
}

data "aws_iam_policy_document" "s3_access" {
  statement {
    effect = "Allow"
    actions = [
      "s3:ListBucket"
    ]
    resources = [
      aws_s3_bucket.backups.arn
    ]
  }

  statement {
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject"
    ]
    resources = [
      "${aws_s3_bucket.backups.arn}/*"
    ]
  }
}

resource "aws_iam_role_policy" "mc" {
  name   = "${local.name_prefix}-s3"
  role   = aws_iam_role.mc.id
  policy = data.aws_iam_policy_document.s3_access.json
}

resource "aws_iam_instance_profile" "mc" {
  name = "${local.name_prefix}-instance-profile"
  role = aws_iam_role.mc.name
  tags = local.tags
}

resource "aws_security_group" "mc" {
  name        = "${local.name_prefix}-sg"
  description = "Security group for Minecraft server"
  vpc_id      = var.vpc_id
  tags        = local.tags

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    ipv6_cidr_blocks = var.enable_ipv6 ? ["::/0"] : []
  }
}

resource "aws_vpc_security_group_ingress_rule" "mc_port_v4" {
  for_each          = toset(var.allowed_minecraft_cidr_blocks)
  security_group_id = aws_security_group.mc.id
  cidr_ipv4         = each.value
  from_port         = 25565
  ip_protocol       = "tcp"
  to_port           = 25565
  description       = "Minecraft TCP from ${each.value}"
}

resource "aws_vpc_security_group_ingress_rule" "ssh_v4" {
  for_each          = toset(var.allowed_ssh_cidr_blocks)
  security_group_id = aws_security_group.mc.id
  cidr_ipv4         = each.value
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
  description       = "SSH from ${each.value}"
}

resource "aws_vpc_security_group_ingress_rule" "rcon_v4" {
  for_each          = var.enable_rcon ? toset(var.allowed_rcon_cidr_blocks) : []
  security_group_id = aws_security_group.mc.id
  cidr_ipv4         = each.value
  from_port         = var.rcon_port
  ip_protocol       = "tcp"
  to_port           = var.rcon_port
  description       = "RCON from ${each.value}"
}

resource "aws_vpc_security_group_ingress_rule" "web_panel_v4" {
  for_each          = var.enable_web_panel ? toset(var.allowed_web_panel_cidr_blocks) : []
  security_group_id = aws_security_group.mc.id
  cidr_ipv4         = each.value
  from_port         = var.web_panel_port
  ip_protocol       = "tcp"
  to_port           = var.web_panel_port
  description       = "Web Panel from ${each.value}"
}

data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

data "aws_subnet" "this" {
  id = var.subnet_id
}

resource "aws_instance" "mc" {
  ami                         = data.aws_ami.al2023.id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [aws_security_group.mc.id]
  key_name                    = var.ssh_key_name
  iam_instance_profile        = aws_iam_instance_profile.mc.name
  associate_public_ip_address = var.use_elastic_ip ? false : var.associate_public_ip
  disable_api_termination     = var.enable_termination_protection
  user_data_base64            = base64encode(local.user_data)
  monitoring                  = false

  root_block_device {
    volume_type = var.root_volume_type
    volume_size = var.root_volume_size_gb
    encrypted   = true
  }

  tags = merge(local.tags, {
    Name = "${local.name_prefix}-server"
  })
}

resource "aws_eip" "mc" {
  count    = var.use_elastic_ip ? 1 : 0
  domain   = "vpc"
  instance = aws_instance.mc.id
  tags     = merge(local.tags, {
    Name = "${local.name_prefix}-eip"
  })
}


