module "networking" {
  source = "../../modules/networking"

  name_prefix        = var.name_prefix
  vpc_cidr           = var.vpc_cidr
  public_subnet_cidr = var.subnet_cidr
}

module "minecraft_preconfigured" {
  source = "../../modules/mc_server"

  name_prefix  = var.name_prefix
  tags         = { Environment = var.environment }
  vpc_id       = module.networking.vpc_id
  subnet_id    = module.networking.public_subnet_id
  ssh_key_name = var.ssh_key_name

  allowed_minecraft_cidr_blocks = ["0.0.0.0/0"]
  allowed_ssh_cidr_blocks       = [format("%s/32", chomp(data.http.myip.response_body))]
  
  enable_rcon              = var.enable_rcon
  rcon_password            = var.rcon_password
  allowed_rcon_cidr_blocks = [format("%s/32", chomp(data.http.myip.response_body))]

  instance_type                 = var.instance_type
  use_elastic_ip                = var.use_elastic_ip
  root_volume_size_gb           = var.root_volume_size_gb
  root_volume_type              = "gp3"
  enable_termination_protection = false

  mc_version   = var.mc_version
  mc_type      = "release"
  server_name  = var.server_name
  java_xms     = var.java_xms
  java_xmx     = var.java_xmx
  backup_preset = var.backup_preset

  enable_web_panel              = var.enable_web_panel
  web_panel_password            = var.web_panel_password
  allowed_web_panel_cidr_blocks = ["0.0.0.0/0"]
}


