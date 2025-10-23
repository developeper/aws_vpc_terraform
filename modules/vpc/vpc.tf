# Creacion de recursos de red
# VPC
resource "aws_vpc" "vpc_aft" {
  cidr_block = var.cidr
  region = var.region
  tags = {
    Name = var.name
  }
}

# Internet Gateway
# No creamos ninguno ya que la salida a Internet se realiza por el hub de comunicaciones

# Subredes privadas
resource "aws_subnet" "private_subnet_aft" {
  count = length(var.private_subnet_cidrs)
  vpc_id = aws_vpc.vpc_aft.id
  cidr_block = var.private_subnet_cidrs[count.index]
  availability_zone = var.azs[count.index]
  tags = {
    Name = var.private_subnet_names[count.index]
  }
}

# Subredes para conexión con Transit Gateway
resource "aws_subnet" "tgw_subnet_aft" {
  count = length(var.tgw_subnet_cidrs)
  vpc_id = aws_vpc.vpc_aft.id
  cidr_block = var.tgw_subnet_cidrs[count.index]
  availability_zone = var.azs[count.index]
  tags = {
    Name = var.tgw_subnet_names[count.index]
  }
}

# Gateway endpoints para acceso a S3 y DynamoDB
resource "aws_vpc_endpoint" "s3_endpoint" {
  vpc_id = aws_vpc.vpc_aft.id
  service_name = "com.amazonaws.${var.region}.s3"
  vpc_endpoint_type = "Gateway"
  tags = {
    Name = "s3-vpc-endpoint-${var.region}"
  }
}

resource "aws_vpc_endpoint" "dynamodb_endpoint" {
  vpc_id = aws_vpc.vpc_aft.id
  service_name = "com.amazonaws.${var.region}.dynamodb"
  vpc_endpoint_type = "Gateway"
  tags = {
    Name = "dynamodb-vpc-endpoint-${var.region}"
  }
}

# Route tables para las diferentes subredes creadas
# Route table para subredes privadas (se crea una sola para todas las subredes al necesitar enrutamiento asimetrico)
resource "aws_route_table" "private_subnet_rtb" {
  vpc_id = aws_vpc.vpc_aft.id
  tags = {
    Name = "private-subnet-rtb-${var.name}"
  }
}
resource "aws_route_table_association" "private_subnet_rtb_assoc" {
  count = length(var.private_subnet_cidrs)
  subnet_id = element(aws_subnet.private_subnet_aft.*.id,count.index)
  route_table_id = aws_route_table.private_subnet_rtb.id
}

# Creamos la route table para la subred de Transit Gateway
resource "aws_route_table" "tgw_subnet_rtb" {
  vpc_id = aws_vpc.vpc_aft.id
  tags = {
    Name = "tgw-subnet-rtb-${var.name}"
  }
}
resource "aws_route_table_association" "tgw_subnet_rtb_assoc" {
  count = length(var.tgw_subnet_cidrs)
  subnet_id = element(aws_subnet.tgw_subnet_aft.*.id,count.index)
  route_table_id = aws_route_table.tgw_subnet_rtb.id
}

# Creamos los Transit Gateway attachments al Transit Gateway en la cuenta hub
resource "aws_ec2_transit_gateway_vpc_attachment" "vpc_tgw_attachment" {
  subnet_ids = aws_subnet.tgw_subnet_aft.*.id
  transit_gateway_id = var.shared_tgw
  vpc_id = aws_vpc.vpc_aft.id
  transit_gateway_default_route_table_association = false
  transit_gateway_default_route_table_propagation = false
  tags = {
    Name = "attgw-${var.name}"
  }
  depends_on = [aws_subnet.tgw_subnet_aft]
}

# Asociamos las rutas a Internet y a las redes del Banco al Transit Gateway
resource "aws_route" "private_subnet_rtb_internet_route" {
  route_table_id = aws_route_table.private_subnet_rtb.id
  destination_cidr_block = "0.0.0.0/0"
  transit_gateway_id = var.shared_tgw
  depends_on = [aws_subnet.tgw_subnet_aft,
                aws_subnet.private_subnet_aft]
}
resource "aws_route" "private_subnet_rtb_BdE_route" {
  route_table_id = aws_route_table.private_subnet_rtb.id
  destination_cidr_block = var.BdE_cidr
  transit_gateway_id = var.shared_tgw
}


