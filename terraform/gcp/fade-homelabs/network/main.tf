module "vpc" {
  source  = "terraform-google-modules/network/google"
  version = "18.4"

  project_id   = var.project_id[terraform.workspace]
  network_name = var.vpc_name[terraform.workspace]
  routing_mode = "GLOBAL"

  subnets = [
    {
      subnet_name           = "public"
      subnet_ip             = var.subnet_public[terraform.workspace]
      subnet_region         = var.region
      subnet_private_access = "false"
      subnet_flow_logs      = "false"
      description           = "This subnet for Public facing resources"
    },
    {
      subnet_name           = "private"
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

## Resources
