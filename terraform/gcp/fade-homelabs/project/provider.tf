terraform {
  required_version = ">= 1.15.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "6.30.0"
    }
  }

  backend "gcs" {
    bucket = "faderosyad-terraform-state"
    prefix = "daedalus/terraform/gcp/fade-homelabs/project"
  }
}

provider "google" {
  project = var.project_id[terraform.workspace]
  region  = var.region
}
