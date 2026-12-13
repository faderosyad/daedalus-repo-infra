locals {
  active_project_id   = lookup(var.project_id, terraform.workspace, null)
  active_project_name = lookup(var.project_name, terraform.workspace, null)
}

resource "google_project" "project" {
  project_id      = local.active_project_id
  name            = local.active_project_name
  billing_account = var.billing_account
  org_id          = var.org_id
  folder_id       = var.folder_id

  lifecycle {
    precondition {
      condition = (
        contains(keys(var.project_id), terraform.workspace) &&
        contains(keys(var.project_name), terraform.workspace)
      )
      error_message = "The active Terraform workspace must exist in both project_id and project_name maps."
    }
  }
}

resource "google_project_service" "enabled" {
  for_each = toset([
    "compute.googleapis.com",
    "storage.googleapis.com",
  ])

  project            = google_project.project.project_id
  service            = each.value
  disable_on_destroy = false
}

moved {
  from = google_project_service.compute
  to   = google_project_service.enabled["compute.googleapis.com"]
}

moved {
  from = google_project_service.storage
  to   = google_project_service.enabled["storage.googleapis.com"]
}
