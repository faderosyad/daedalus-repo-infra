locals {
  active_project_id   = lookup(var.project_id, terraform.workspace, null)
  supported_workspace = contains(keys(var.project_id), terraform.workspace)
}

data "google_compute_network" "vpc" {
  project = local.active_project_id
  name    = "fade-codex-test-${terraform.workspace}"

  lifecycle {
    precondition {
      condition     = local.supported_workspace
      error_message = "The active Terraform workspace must be defined in the project_id map."
    }
  }
}

data "google_compute_subnetwork" "subnet" {
  project = local.active_project_id
  name    = "ai-subnet${terraform.workspace}"
  region  = var.region

  lifecycle {
    precondition {
      condition     = local.supported_workspace
      error_message = "The active Terraform workspace must be defined in the project_id map."
    }
  }
}

data "google_compute_image" "ubuntu_2604" {
  project = "ubuntu-os-cloud"
  family  = "ubuntu-2604-lts-amd64"
}

resource "google_compute_instance" "haproxy" {
  project                   = local.active_project_id
  name                      = "haproxy-${terraform.workspace}"
  machine_type              = "e2-small"
  zone                      = var.zone
  allow_stopping_for_update = true

  boot_disk {
    auto_delete = true

    initialize_params {
      image = data.google_compute_image.ubuntu_2604.self_link
      size  = 50
      type  = "pd-standard"
    }
  }

  network_interface {
    network    = data.google_compute_network.vpc.self_link
    subnetwork = data.google_compute_subnetwork.subnet.self_link
  }

  labels = {
    environment = terraform.workspace
    purpose     = "haproxy"
  }

  lifecycle {
    ignore_changes = [boot_disk[0].initialize_params[0].image]
  }
}
