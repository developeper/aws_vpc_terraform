# Plantilla principal que invoca los modulos de creacion de recursos
# Creacion de VPC
# Incluye VPC gateway endpoints a S3 y DynamoDB
module "vpc" {
  source = "./modules/vpc/"

  name = local.vpc_name
  cidr = local.vpc_cidr
  region = local.region

  azs                 = local.azs
  # Solo se crean subredes privadas y las de conexion al Transit Gateway en el modelo Hub & Spoke
  # Subredes privadas, dividimos el rango de la VPC en 4 y utilizamos los tres primeros
  private_subnet_cidrs     = [for k, v in local.azs : cidrsubnet(local.vpc_cidr, 2, k)]
  # Subredes de conexion al TGW, dividimos en 8 el rango de la VPC y consumimos los rangos finales
  tgw_subnet_cidrs        = [for k, v in local.azs : cidrsubnet(local.vpc_cidr, 4, k + 12)]
  
  # Construimos los nombres de las subredes privadas
  private_subnet_names = [for zone in azs : "snet-${local.nombre_cuenta}-${zone}-aws-vm"]
  # Igualmente, para las subredes de conexion al TGW
  tgw_subnet_names    = [for zone in azs : "snet-${local.nombre_cuenta}-${zone}-aws-vm"]

  # ID del Transit Gateway que se crea en el modelo Hub & Spoke
  shared_tgw = local.hub_tgw_id
  # CIDR de la red de Banco de España
  BdE_cidr = local.BdE_cidr

  tags = local.common_tags
}
