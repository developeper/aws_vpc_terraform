locals {
  nombre_cuenta = "lza-terraform-pro"
  vpc_name      = "vpc-$(local.nombre_cuenta)-aws"
  vpc_cidr      = "10.122.9.0/24"
  aplicacion    = "LZA"
  region        = "eu-south-2"
  azs           = slice(data.aws_availability_zones.available.names, 0, 3)
  hub_tgw_id    = "tgw-0a3d7053b8bffcbbe"
  BdE_cidr      = "172.16.0.0/12"
}

locals {
  common_tags = {
    Entorno       = "PRO"
    CAM           = local.aplicacion
    Responsable   = "jose.lopezr@bde.es"
    }
}