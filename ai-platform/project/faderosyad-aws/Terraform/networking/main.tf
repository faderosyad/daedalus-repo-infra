locals {
  environment  = terraform.workspace
  subnet_cidrs = var.subnet_cidrs[local.environment]

  public_subnets = {
    for index, az in var.availability_zones : az => {
      cidr = local.subnet_cidrs.public[index]
    }
  }
  private_subnets = {
    for index, az in var.availability_zones : az => {
      cidr = local.subnet_cidrs.private[index]
    }
  }
}

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr[local.environment]
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "faderosyad-vpc-${local.environment}"
  }
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "faderosyad-igw-${local.environment}"
  }
}

resource "aws_subnet" "public" {
  for_each = local.public_subnets

  vpc_id                  = aws_vpc.main.id
  availability_zone       = each.key
  cidr_block              = each.value.cidr
  map_public_ip_on_launch = true

  tags = {
    Name = "faderosyad-public-${each.key}-${local.environment}"
    Tier = "public"
  }
}

resource "aws_subnet" "private" {
  for_each = local.private_subnets

  vpc_id                  = aws_vpc.main.id
  availability_zone       = each.key
  cidr_block              = each.value.cidr
  map_public_ip_on_launch = false

  tags = {
    Name = "faderosyad-private-${each.key}-${local.environment}"
    Tier = "private"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "faderosyad-public-${local.environment}"
  }
}

resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public

  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}
