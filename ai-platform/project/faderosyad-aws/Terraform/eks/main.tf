locals {
  environment            = terraform.workspace
  cluster_name           = "faderosyad-eks-${local.environment}"
  node_group_name        = "faderosyad-eks-ng-${local.environment}"
  cluster_version        = lookup(var.cluster_version, local.environment, null)
  endpoint_public_access = lookup(var.endpoint_public_access, local.environment, false)
  public_access_cidrs    = lookup(var.public_access_cidrs, local.environment, [])
  log_retention_days     = lookup(var.log_retention_days, local.environment, 7)
  node_group             = lookup(var.node_group_config, local.environment, null)
  valid_workspace = (
    contains(keys(var.cluster_version), local.environment) &&
    contains(keys(var.endpoint_public_access), local.environment) &&
    contains(keys(var.public_access_cidrs), local.environment) &&
    contains(keys(var.log_retention_days), local.environment) &&
    contains(keys(var.node_group_config), local.environment)
  )
}

data "aws_vpc" "main" {
  filter {
    name   = "tag:Name"
    values = ["faderosyad-vpc-${local.environment}"]
  }
}

data "aws_subnets" "private" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.main.id]
  }

  filter {
    name   = "tag:Tier"
    values = ["private"]
  }
}

resource "aws_cloudwatch_log_group" "eks" {
  name              = "/aws/eks/${local.cluster_name}/cluster"
  retention_in_days = local.log_retention_days

  tags = {
    Name = "faderosyad-eks-logs-${local.environment}"
  }
}

resource "aws_eks_cluster" "main" {
  name     = local.cluster_name
  role_arn = aws_iam_role.eks_cluster.arn
  version  = local.cluster_version

  upgrade_policy {
    support_type = "STANDARD"
  }

  access_config {
    authentication_mode                         = "API_AND_CONFIG_MAP"
    bootstrap_cluster_creator_admin_permissions = true
  }

  vpc_config {
    subnet_ids              = data.aws_subnets.private.ids
    endpoint_private_access = true
    endpoint_public_access  = local.endpoint_public_access
    public_access_cidrs     = local.endpoint_public_access ? local.public_access_cidrs : null
  }

  enabled_cluster_log_types = ["api", "audit", "authenticator"]

  tags = {
    Name = local.cluster_name
  }

  depends_on = [
    aws_iam_role_policy_attachment.eks_cluster,
    aws_cloudwatch_log_group.eks,
  ]

  lifecycle {
    precondition {
      condition     = local.valid_workspace
      error_message = "Workspace '${local.environment}' is not supported. Select one of: dev, stg, prd."
    }
  }
}

resource "aws_eks_node_group" "main" {
  cluster_name    = aws_eks_cluster.main.name
  node_group_name = local.node_group_name
  node_role_arn   = aws_iam_role.eks_node_group.arn
  subnet_ids      = data.aws_subnets.private.ids

  ami_type       = "AL2023_x86_64_STANDARD"
  capacity_type  = try(local.node_group.capacity_type, null)
  instance_types = try(local.node_group.instance_types, [])
  disk_size      = try(local.node_group.disk_size, null)

  scaling_config {
    min_size     = try(local.node_group.min_size, 1)
    desired_size = try(local.node_group.desired_size, 1)
    max_size     = try(local.node_group.max_size, 1)
  }

  update_config {
    max_unavailable = 1
  }

  tags = {
    Name = local.node_group_name
  }

  lifecycle {
    ignore_changes = [scaling_config[0].desired_size]
  }

  depends_on = [
    aws_iam_role_policy_attachment.eks_node_worker,
    aws_iam_role_policy_attachment.eks_node_cni,
    aws_iam_role_policy_attachment.eks_node_ecr,
  ]
}
