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

variable "billing_account" {
  description = "Billing account ID to associate with each new project."
  type        = string
  default     = "01780F-F313CC-94A0E8"
}

variable "org_id" {
  description = "Optional organization ID under which to create the projects."
  type        = string
  default     = null
}

variable "folder_id" {
  description = "Optional folder ID under which to create the projects."
  type        = string
  default     = null
}

variable "region" {
  description = "Region for the environment subnets."
  type        = string
  default     = "asia-southeast2"
}
