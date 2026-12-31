variable "project_id" {
  description = "Project ID of the project created by the project Terraform root, keyed by workspace."
  type        = map(string)
  default = {
    dev = "fade-homelabs-dev"
    prd = "fade-homelabs-prd"
  }
}

variable "region" {
  description = "Region for the environment."
  type        = string
  default     = "asia-southeast2"
}

variable "vpc_name" {
  description = "Project ID of the project created by the project Terraform root, keyed by workspace."
  type        = map(string)
  default = {
    dev = "homelabs-network-dev"
    prd = "homelabs-network-prd"
  }
}

variable "vpc_name" {
  description = "Project ID of the project created by the project Terraform root, keyed by workspace."
  type        = map(string)
  default = {
    dev = "homelabs-network-dev"
    prd = "homelabs-network-prd"
  }
}
