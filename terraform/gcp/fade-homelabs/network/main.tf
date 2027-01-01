# -----------------------------------------------------------------------------
# VPC CREATION
# -----------------------------------------------------------------------------
module "vpc" {
  source  = "terraform-google-modules/network/google"
  version = "18.4"

  project_id   = var.project_id[terraform.workspace]
  network_name = var.vpc_name[terraform.workspace]
  routing_mode = "REGIONAL"

  subnets = [
    {
      subnet_name           = var.subnet_name[terraform.workspace]
      subnet_ip             = var.subnet_private[terraform.workspace]
      subnet_region         = var.region
      subnet_private_access = "true"
      subnet_flow_logs      = "false"
      description           = "This subnet for Private facing resources"
    }
  ]

  secondary_ranges = {
    private = [
      {
        range_name    = "gke-pods"
        ip_cidr_range = var.gke_secondary_pods[terraform.workspace]
      },
      {
        range_name    = "gke-services"
        ip_cidr_range = var.gke_secondary_service[terraform.workspace]
      }
    ]
  }
}

# -----------------------------------------------------------------------------
# External Address
# -----------------------------------------------------------------------------
resource "google_compute_address" "external_ip_address" {
  depends_on = [module.vpc]

  name         = "external-address-nat-${var.project_id[terraform.workspace]}"
  region       = var.region
  network_tier = "PREMIUM"
}

# -----------------------------------------------------------------------------
# Cloud Router and Cloud NAT
# -----------------------------------------------------------------------------
resource "google_compute_router" "router" {
  depends_on = [
    module.vpc,
    google_compute_address.external_ip_address
  ]

  name    = "router-${var.project_id[terraform.workspace]}"
  network = module.vpc.network_name
  region  = var.region
  project = var.project_id[terraform.workspace]

  bgp {
    asn = var.cloud_router_asn[terraform.workspace]
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_compute_router_nat" "nat" {
  depends_on = [google_compute_router.router]

  provider = google-beta
  name     = "nat-${var.project_id[terraform.workspace]}"
  project  = var.project_id[terraform.workspace]
  router   = google_compute_router.router.name
  region   = google_compute_router.router.region

  nat_ip_allocate_option = "MANUAL_ONLY"
  nat_ips                = [google_compute_address.external_ip_address.self_link]

  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"
  subnetwork {
    name                    = module.vpc.subnets_names[0]
    source_ip_ranges_to_nat = ["PRIMARY_IP_RANGE"]
  }

  enable_endpoint_independent_mapping = false
  enable_dynamic_port_allocation      = true

  min_ports_per_vm = 128

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }

  lifecycle {
    prevent_destroy = false
  }
}

# -----------------------------------------------------------------------------
# PRIVATE SERVICE ACCESS CREATION
# -----------------------------------------------------------------------------
resource "google_compute_global_address" "global_address" {
  depends_on = [module.vpc]

  address       = var.ip_range_psa[terraform.workspace]
  address_type  = "INTERNAL"
  name          = "google-internal-global-address-${var.project_id[terraform.workspace]}"
  network       = module.vpc.network_self_link
  prefix_length = "22"
  project       = var.project_id[terraform.workspace]
  purpose       = "VPC_PEERING"

  lifecycle {
    prevent_destroy = false
  }
}

resource "google_service_networking_connection" "peering_connection" {
  depends_on = [google_compute_global_address.global_address]

  network = var.ip_range_psa[terraform.workspace]
  reserved_peering_ranges = [
    "google-internal-global-address-${var.project_id[terraform.workspace]}",
  ]
  service = "servicenetworking.googleapis.com"

  lifecycle {
    prevent_destroy = false
  }
}

