locals {
  name_prefix = coalesce(var.name_prefix, "minecraft")
  tags        = merge({ "Project" = "minecraft" }, var.tags)
  backup_presets = {
    none    = { freq_minutes = 0, lifecycle_days = 7 }
    basic   = { freq_minutes = 1440, lifecycle_days = 7 }
    premium = { freq_minutes = 60, lifecycle_days = 30 }
  }
  effective_backup_freq = coalesce(
    var.mc_backup_freq_minutes,
    local.backup_presets[var.backup_preset].freq_minutes
  )
  
  effective_lifecycle_days = coalesce(
    var.bucket_lifecycle_days,
    local.backup_presets[var.backup_preset].lifecycle_days
  )
}

locals {
  user_data = templatefile("${path.module}/user_data.sh.tftpl", {
    mc_root                 = var.mc_root
    mc_bucket               = aws_s3_bucket.backups.bucket
    mc_type                 = var.mc_type
    mc_version              = var.mc_version
    java_xmx                = var.java_xmx
    java_xms                = var.java_xms
    mc_backup_freq_minutes  = local.effective_backup_freq
    enable_rcon             = var.enable_rcon
    rcon_port               = var.rcon_port
    rcon_password           = coalesce(var.rcon_password, "changeme")
    server_name             = coalesce(var.server_name, "")
    enable_web_panel        = var.enable_web_panel
    web_panel_port          = var.web_panel_port
    web_panel_user          = var.web_panel_user
    web_panel_password      = coalesce(var.web_panel_password, "changeme")
  })
}


