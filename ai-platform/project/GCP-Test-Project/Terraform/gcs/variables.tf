variable "project_id" {
  description = "Project ID of the project created by the project Terraform root, keyed by workspace."
  type        = map(string)
  default = {
    dev = "fade-codex-test-dev"
    prd = "fade-codex-test-prd"
  }
}

variable "bucket_1_lifecycle_days" {
  description = "Object age in days before deletion from bucket 1; null means no lifecycle deletion."
  type        = map(number)
  default = {
    dev = 3
    prd = null
  }
}

variable "bucket_2_lifecycle_days" {
  description = "Object age in days before deletion from bucket 2; null means no lifecycle deletion."
  type        = map(number)
  default = {
    dev = 1
    prd = null
  }
}

variable "region" {
  description = "Region for the environment subnets."
  type        = string
  default     = "asia-southeast2"
}
