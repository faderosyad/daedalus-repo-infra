variable "project_id" {
  description = "Project ID of the project created by the project Terraform root, keyed by workspace."
  type        = map(string)
  default = {
    dev = "fade-homelabs-dev"
    prd = "fade-homelabs-prd"
  }
}

variable "region" {
  description = "Region for the environment. Single Region as i dont really need multi region for now."
  type        = string
  default     = "asia-southeast2"
}

variable "vpc_name" {
  description = "The name of the VPC that will be use for this Project."
  type        = map(string)
  default = {
    dev = "homelabs-network-dev"
    prd = "homelabs-network-prd"
  }
}

variable "subnet_name" {
  description = "The name of the Subnet that will be use for this Project."
  type        = map(string)
  default = {
    dev = "homelabs-subnet-dev"
    prd = "homelabs-subnet-prd"
  }
}

variable "subnet_private" {
  type        = map(string)
  description = "CIDR block for VPC"
  default = {
    dev = "192.168.10.0/24"
    prd = "192.168.11.0/24"
  }
}

variable "gke_secondary_pods" {
  description = "CIDR block for POD"
  type        = map(string)
  default = {
    dev = "10.10.0.0/16"
    prd = "10.11.0.0/16"
  }
}

variable "gke_secondary_service" {
  description = "CIDR block for Services"
  type        = map(string)
  default = {
    dev = "10.20.0.0/16"
    prd = "10.21.0.0/16"
  }
}

variable "ip_range_psa" {
  description = "CIDR block for private service address"
  type        = map(string)
  default = {
    dev = "10.254.0.0"
    prd = "10.254.8.0"
  }
}

variable "cloud_router_asn" {
  type = map(string)
  default = {
    "dev" = "64539"
    "prd" = "65001"
  }
}
