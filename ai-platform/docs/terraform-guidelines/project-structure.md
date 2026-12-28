# Terraform Standard Resource-Domain Layout

Every project keeps its Terraform code under `project/<project-name>/Terraform/`, split into independent root directories by resource domain.

## Required Files Per Root

Each resource-domain directory is an independent Terraform root and contains:

- `terraform.tf` — `required_version`, pinned `required_providers`, and unique GCS `backend "gcs"` prefix
- `providers.tf` — cloud provider config (`default_tags` on AWS; fixed bootstrap project/region on GCP)
- `variables.tf` — shared single-value variables and workspace-keyed `map(...)` variables
- `main.tf` — resources, `locals`, `data` lookups, and workspace preconditions
- `outputs.tf` — values exposed for operators or downstream roots
- `.terraform.lock.hcl` — committed provider dependency lock file

Also maintain `project/<project-name>/Terraform/README.md` with:
- Domain overview and resource summary tables
- Backend prefixes and workspace setup commands
- Provider version notes and explicit apply order

## Current Repository Layouts

```text
project/
├── faderosyad-aws/
│   ├── README.md
│   └── Terraform/
│       ├── README.md
│       ├── networking/          # VPC, public/private subnets, IGW, public route table
│       └── s3/                  # Private S3 bucket, encryption, TLS policy, lifecycle
└── GCP-Test-Project/
    ├── README.md
    └── Terraform/
        ├── README.md
        ├── project/             # GCP project and enabled APIs (apply first)
        ├── networking/          # VPC and subnet (stay together)
        ├── gcs/                 # Purpose-named buckets and lifecycle rules
        ├── pritunl-vpn/         # Private VM; reads VPC/subnet via data sources
        └── haproxy/             # Private VM; reads VPC/subnet via data sources
```

## Grouping Rules

- **Keep coupled network resources together**: VPC, subnets, internet gateways, and route tables belong in one `networking/` root.
- **No cross-root references**: One root cannot reference `resource.name` from a sibling root. Use aligned workspace-keyed variables, `data` lookups, or `terraform_remote_state` outputs instead.
- **Only add domains the project needs**: Do not scaffold empty domain folders ahead of requirements.
