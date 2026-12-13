variable "project_id" {
  description = "GCP project IDs keyed by Terraform workspace."
  type        = map(string)
  default = {
    dev = "fade-codex-test-dev"
    prd = "fade-codex-test-prd"
  }
}

variable "region" {
  description = "Region containing the target subnet."
  type        = string
  default     = "asia-southeast2"
}

variable "zone" {
  description = "Zone for the HAProxy VM."
  type        = string
  default     = "asia-southeast2-a"
}
