locals {
  environment  = terraform.workspace
  subnet_cidrs = lookup(var.subnet_cidrs, local.environment, null)

  public_subnets = local.subnet_cidrs == null ? {} : {
    for index, az in var.availability_zones : az => {
      cidr = local.subnet_cidrs.public[index]
    }
  }
  private_subnets = local.subnet_cidrs == null ? {} : {
    for index, az in var.availability_zones : az => {
      cidr = local.subnet_cidrs.private[index]
    }
  }
}

resource "aws_vpc" "main" {
  cidr_block           = lookup(var.vpc_cidr, local.environment, null)
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "faderosyad-vpc-${local.environment}"
  }

  lifecycle {
    precondition {
      condition     = contains(keys(var.vpc_cidr), local.environment) && contains(keys(var.subnet_cidrs), local.environment)
      error_message = "Workspace '${local.environment}' is not supported. Select one of: dev, stg, prd."
    }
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
    Name                                                        = "faderosyad-public-${each.key}-${local.environment}"
    Tier                                                        = "public"
    "kubernetes.io/role/elb"                                    = "1"
    "kubernetes.io/cluster/faderosyad-eks-${local.environment}" = "shared"
  }
}

resource "aws_subnet" "private" {
  for_each = local.private_subnets

  vpc_id                  = aws_vpc.main.id
  availability_zone       = each.key
  cidr_block              = each.value.cidr
  map_public_ip_on_launch = false

  tags = {
    Name                                                        = "faderosyad-private-${each.key}-${local.environment}"
    Tier                                                        = "private"
    "kubernetes.io/role/internal-elb"                           = "1"
    "kubernetes.io/cluster/faderosyad-eks-${local.environment}" = "shared"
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

resource "aws_eip" "nat" {
  domain = "vpc"

  tags = {
    Name = "faderosyad-nat-eip-${local.environment}"
  }

  depends_on = [aws_internet_gateway.main]
}

resource "aws_nat_gateway" "main" {
  allocation_id = aws_eip.nat.id
  subnet_id     = try(aws_subnet.public[var.availability_zones[0]].id, null)

  tags = {
    Name = "faderosyad-nat-${local.environment}"
  }

  depends_on = [aws_internet_gateway.main]
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.main.id
  }

  tags = {
    Name = "faderosyad-private-${local.environment}"
  }
}

resource "aws_route_table_association" "private" {
  for_each = aws_subnet.private

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private.id
}
