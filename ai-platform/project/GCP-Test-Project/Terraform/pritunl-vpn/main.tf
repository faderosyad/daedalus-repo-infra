data "google_compute_network" "vpc" {
  project = var.project_id[terraform.workspace]
  name    = "fade-codex-test-${terraform.workspace}"
}

data "google_compute_subnetwork" "subnet" {
  project = var.project_id[terraform.workspace]
  name    = "ai-subnet${terraform.workspace}"
  region  = var.region
}

data "google_compute_image" "ubuntu_2604" {
  project = "ubuntu-os-cloud"
  family  = "ubuntu-2604-lts-amd64"
}

resource "google_compute_instance" "pritunl_vpn" {
  project                   = var.project_id[terraform.workspace]
  name                      = "pritunl-vpn-${terraform.workspace}"
  machine_type              = "e2-small"
  zone                      = var.zone
  can_ip_forward            = true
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
    purpose     = "pritunl-vpn"
  }
}
