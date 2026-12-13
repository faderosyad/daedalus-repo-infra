variable "project_id" {
  description = "Project ID of the project created by the project Terraform root, keyed by workspace."
  type        = map(string)
  default = {
    dev = "fade-codex-test-dev"
    prd = "fade-codex-test-prd"
  }
}

variable "bucket_image_lifecycle_days" {
  description = "Object age in days before deletion from the image bucket; null means no lifecycle deletion."
  type        = map(number)
  default = {
    dev = 3
    prd = null
  }
}

variable "bucket_data_lifecycle_days" {
  description = "Object age in days before deletion from the data bucket; null means no lifecycle deletion."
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
