output "instance_id" {
  description = "ID of the Minecraft EC2 instance"
  value       = aws_instance.mc.id
}

output "public_ip" {
  description = "Public IP of the Minecraft server"
  value       = var.use_elastic_ip ? aws_eip.mc[0].public_ip : aws_instance.mc.public_ip
}

output "public_dns" {
  description = "Public DNS of the Minecraft server"
  value       = aws_instance.mc.public_dns
}

output "security_group_id" {
  description = "Security Group ID"
  value       = aws_security_group.mc.id
}

output "s3_bucket_name" {
  description = "Name of the S3 backups bucket"
  value       = aws_s3_bucket.backups.bucket
}

output "elastic_ip" {
  description = "Elastic IP address (if enabled)"
  value       = var.use_elastic_ip ? aws_eip.mc[0].public_ip : null
}

output "rcon_enabled" {
  description = "Whether RCON is enabled"
  value       = var.enable_rcon
}

output "rcon_port" {
  description = "RCON port (if enabled)"
  value       = var.enable_rcon ? var.rcon_port : null
}

output "web_panel_url" {
  description = "Web panel URL (if enabled)"
  value       = var.enable_web_panel ? "http://${var.use_elastic_ip ? aws_eip.mc[0].public_ip : aws_instance.mc.public_ip}${var.web_panel_port != 80 ? ":${var.web_panel_port}" : ""}" : null
}

output "web_panel_user" {
  description = "Web panel admin username (if enabled)"
  value       = var.enable_web_panel ? var.web_panel_user : null
}


