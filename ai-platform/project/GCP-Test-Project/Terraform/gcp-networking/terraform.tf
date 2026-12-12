terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "6.30.0"
    }
  }

  backend "gcs" {
    bucket = "faderosyad-terraform-state"
    prefix = "terraform/daedalus/ai-platform/project/gcp-test-project/gcp-networking/"
  }
}
