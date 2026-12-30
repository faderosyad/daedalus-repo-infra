resource "google_project" "fade_homelabs_project" {
  name                = var.project_name[terraform.workspace]
  project_id          = var.project_id[terraform.workspace]
  billing_account     = var.billing_account_id
  deletion_policy     = "DELETE"
  auto_create_network = false
}

module "project-services" {
  depends_on = [google_project.fade_homelabs_project]

  source  = "terraform-google-modules/project-factory/google//modules/project_services"
  version = "18.4"

  project_id = var.project_id[terraform.workspace]

  activate_apis = [
    "iam.googleapis.com",
    "compute.googleapis.com",
    "storage.googleapis.com",
    "container.googleapis.com",
    "artifactregistry.googleapis.com",
    "logging.googleapis.com",
    "monitoring.googleapis.com",
    "memcache.googleapis.com",
    "sqladmin.googleapis.com",
    "pubsub.googleapis.com",
    "servicenetworking.googleapis.com",
    "oslogin.googleapis.com"
  ]
}

resource "google_compute_project_metadata_item" "oslogin" {
  depends_on = [module.project-services]

  project = var.project_id[terraform.workspace]
  key     = "enable-oslogin"
  value   = "TRUE"
}
