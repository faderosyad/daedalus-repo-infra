variable "project_id" {
  description = "Project IDs keyed by Terraform workspace."
  type        = map(string)
  default = {
    dev = "fade-codex-test-dev"
    prd = "fade-codex-test-prd"
  }
}

variable "project_name" {
  description = "Project names keyed by Terraform workspace."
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
