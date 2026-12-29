variable "region" {
  description = "AWS region hosting the EKS cluster resources."
  type        = string
  default     = "ap-southeast-3"
}

variable "cluster_version" {
  description = "Kubernetes control plane version for each workspace."
  type        = map(string)
  default = {
    dev = "1.37"
    stg = "1.37"
    prd = "1.37"
  }
}

variable "endpoint_public_access" {
  description = "Whether the EKS public API server endpoint is enabled per workspace. Defaults to false (private-only) in prd."
  type        = map(bool)
  default = {
    dev = true
    stg = true
    prd = false
  }
}

variable "public_access_cidrs" {
  description = "CIDR blocks allowed to reach the EKS public API endpoint per workspace when endpoint_public_access is true. Restrict dev/stg to trusted operator/VPN IPs where possible; prd defaults to private-only."
  type        = map(list(string))
  default = {
    dev = ["0.0.0.0/0"]
    stg = ["0.0.0.0/0"]
    prd = []
  }
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days for EKS control plane logs per workspace."
  type        = map(number)
  default = {
    dev = 7
    stg = 14
    prd = 30
  }
}

variable "node_group_config" {
  description = "Managed node group sizing and compute settings for each workspace."
  type = map(object({
    instance_types = list(string)
    capacity_type  = string
    min_size       = number
    desired_size   = number
    max_size       = number
    disk_size      = number
  }))
  default = {
    dev = {
      instance_types = ["t3.medium"]
      capacity_type  = "SPOT"
      min_size       = 1
      desired_size   = 2
      max_size       = 3
      disk_size      = 20
    }
    stg = {
      instance_types = ["t3.medium"]
      capacity_type  = "SPOT"
      min_size       = 2
      desired_size   = 2
      max_size       = 4
      disk_size      = 30
    }
    prd = {
      instance_types = ["t3.large"]
      capacity_type  = "ON_DEMAND"
      min_size       = 2
      desired_size   = 3
      max_size       = 6
      disk_size      = 50
    }
  }
}
