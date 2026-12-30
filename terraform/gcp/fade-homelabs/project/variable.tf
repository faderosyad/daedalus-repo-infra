variable "project_name" {
  description = "Project Name of the project. to minimize confusion it equal to project ids."
  type        = map(string)
  default = {
    dev = "fade-homelabs-dev"
    prd = "fade-homelabs-prd"
  }
}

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

variable "billing_account_id" {
  description = "Billing Account that being used for this project"
  type        = string
  default     = "01780F-F313CC-94A0E8"
}
