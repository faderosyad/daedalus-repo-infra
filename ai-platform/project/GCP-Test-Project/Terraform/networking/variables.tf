variable "project_id" {
  description = "Project ID that will be use for this project"
  type        = map(string)
  default = {
    dev = "fade-codex-test-dev"
    prd = "fade-codex-test-prd"
  }
}

variable "project_name" {
  description = "Project name that will be use for this project"
  type        = map(string)
  default = {
    dev = "fade-codex-test-dev"
    prd = "fade-codex-test-prd"
  }
}

variable "subnet_cidr" {
  description = "Subnet CIDR for each Project"
  type        = map(string)
  default = {
    dev = "10.10.0.0/24"
    prd = "10.11.0.0/24"
  }
}

variable "region" {
  description = "Region for the environment subnets."
  type        = string
  default     = "asia-southeast2"
}
