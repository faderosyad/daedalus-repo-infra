# Terraform Standard Module Layout:

[Project-Name]
├── Terraform/
│   ├── [Resource-Group-Name]/             # e.g., GCP Networking, GKE
│   │   ├── main.tf                        # Required: primary resources
│   │   ├── variables.tf                   # Required: input variables
│   │   ├── outputs.tf                     # Optional: output values
│   │   ├── providers.tf                   # Required: provider configuration
│   │   └── terraform.tf                   # Required: Terraform version constraints
│   └── README.md                          # Required: resource documentation

# Example
ProjectX/
├── Terraform/
│   ├── gcp-networking/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   ├── providers.tf
│   │   └── versions.tf
│   │
│   └── gke/
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       ├── providers.tf
│       └── versions.tf
│
└── README.md