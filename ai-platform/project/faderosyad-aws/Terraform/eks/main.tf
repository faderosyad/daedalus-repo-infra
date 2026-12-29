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

resource "terraform_data" "workspace_guard" {
  input = local.environment

  lifecycle {
    precondition {
      condition     = local.valid_workspace
      error_message = "Workspace '${local.environment}' is not supported. Select one of: dev, stg, prd."
    }
  }
}

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "21.31.0"

  name               = local.cluster_name
  kubernetes_version = local.cluster_version

  upgrade_policy = {
    support_type = "STANDARD"
  }

  authentication_mode                      = "API_AND_CONFIG_MAP"
  enable_cluster_creator_admin_permissions = true
  enable_irsa                              = true

  vpc_id     = data.aws_vpc.main.id
  subnet_ids = data.aws_subnets.private.ids

  endpoint_private_access      = true
  endpoint_public_access       = local.endpoint_public_access
  endpoint_public_access_cidrs = local.endpoint_public_access ? local.public_access_cidrs : []

  enabled_log_types                      = ["api", "audit", "authenticator"]
  create_cloudwatch_log_group            = true
  cloudwatch_log_group_retention_in_days = local.log_retention_days

  addons = {
    vpc-cni = {
      before_compute              = true
      most_recent                 = true
      resolve_conflicts_on_create = "OVERWRITE"
      resolve_conflicts_on_update = "PRESERVE"
    }
    kube-proxy = {
      before_compute              = true
      most_recent                 = true
      resolve_conflicts_on_create = "OVERWRITE"
      resolve_conflicts_on_update = "PRESERVE"
    }
    eks-pod-identity-agent = {
      before_compute              = true
      most_recent                 = true
      resolve_conflicts_on_create = "OVERWRITE"
      resolve_conflicts_on_update = "PRESERVE"
    }
    coredns = {
      most_recent                 = true
      resolve_conflicts_on_create = "OVERWRITE"
      resolve_conflicts_on_update = "PRESERVE"
    }
    aws-ebs-csi-driver = {
      most_recent                 = true
      resolve_conflicts_on_create = "OVERWRITE"
      resolve_conflicts_on_update = "PRESERVE"
    }
  }

  eks_managed_node_groups = local.node_group == null ? {} : {
    main = {
      name            = local.node_group_name
      use_name_prefix = false
      ami_type        = "AL2023_x86_64_STANDARD"
      instance_types  = local.node_group.instance_types
      capacity_type   = local.node_group.capacity_type
      min_size        = local.node_group.min_size
      desired_size    = local.node_group.desired_size
      max_size        = local.node_group.max_size
      disk_size       = local.node_group.disk_size

      update_config = {
        max_unavailable = 1
      }
    }
  }

  depends_on = [terraform_data.workspace_guard]
}

module "ebs_csi_pod_identity" {
  source  = "terraform-aws-modules/eks-pod-identity/aws"
  version = "2.12.0"

  name                      = "faderosyad-eks-ebs-csi-${local.environment}"
  use_name_prefix           = false
  attach_aws_ebs_csi_policy = true

  trust_policy_conditions = [
    {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    },
    {
      test     = "StringEquals"
      variable = "aws:SourceArn"
      values   = ["arn:${data.aws_partition.current.partition}:eks:${var.region}:${data.aws_caller_identity.current.account_id}:cluster/${local.cluster_name}"]
    },
  ]

  associations = {
    ebs_csi = {
      cluster_name    = module.eks.cluster_name
      namespace       = "kube-system"
      service_account = "ebs-csi-controller-sa"
    }
  }
}
