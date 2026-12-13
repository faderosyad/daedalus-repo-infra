# Terraform Standard Resource-Domain Layout

[Project-Name]
├── Terraform/
│   ├── README.md                          # Required: domain overview and deployment order
│   ├── project/                           # Example independent Terraform root
│   ├── networking/                        # VPC and subnet stay together
│   ├── gcs/                               # Example independent Terraform root
│   └── pritunl-vpn/                       # Example VM resource-domain root

Each resource-domain directory is an independent Terraform root and contains its own `main.tf`, `variables.tf`, `providers.tf`, `terraform.tf`, optional `outputs.tf`, `.terraform.lock.hcl`, and unique backend prefix. Add or omit domain directories according to the project's requirements.

Keep tightly coupled networking resources, such as a VPC and its subnets, in the same `networking/` root. A root must not directly reference Terraform resource addresses from another root; pass values through inputs or use remote state outputs when needed.

# Example
ProjectX/
├── README.md
└── Terraform/
    ├── README.md
    ├── project/
    │   ├── main.tf
    │   ├── variables.tf
    │   ├── outputs.tf
    │   ├── providers.tf
    │   ├── terraform.tf
    │   └── .terraform.lock.hcl
    ├── networking/
    │   └── ...
    ├── gcs/
    │   └── ...
    └── pritunl-vpn/
        └── ...
