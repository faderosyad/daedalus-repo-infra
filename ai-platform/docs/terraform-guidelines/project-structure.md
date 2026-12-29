# Terraform Standard Resource-Domain Layout

Every project keeps its Terraform code under `project/<project-name>/Terraform/`, split into independent root directories by resource domain.

## Required Files Per Root

Each resource-domain directory is an independent Terraform root and contains:

- `terraform.tf` — `required_version`, exact pinned `required_providers`, and unique GCS `backend "gcs"` prefix
- `providers.tf` — cloud provider config (`default_tags` on AWS; fixed bootstrap project/region on GCP)
- `variables.tf` — shared single-value variables and workspace-keyed `map(...)` variables
- `data.tf` — all `data` source lookups centralized in one file (whenever the root reads external/sibling data)
- `main.tf` — pinned public module calls, resources, `locals`, and workspace preconditions
- `outputs.tf` — values exposed for operators or downstream roots
- `.terraform.lock.hcl` — committed provider dependency lock file

Also maintain `project/<project-name>/Terraform/README.md` with:
- Domain overview and resource summary tables
- Pinned provider and module versions
- Backend prefixes and workspace setup commands
- Explicit apply order

## Current Repository Layouts

```text
project/
├── faderosyad-aws/
│   ├── README.md
│   └── Terraform/
│       ├── README.md
│       ├── networking/          # VPC, public/private subnets, IGW, NAT GW, route tables
│       ├── eks/                 # EKS cluster, managed node groups, addons (pinned public modules)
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

- **Keep coupled network resources together**: VPC, subnets, internet gateways, NAT gateways, and route tables belong in one `networking/` root.
- **Keep `data` blocks in `data.tf`**: Do not scatter `data` sources across `main.tf`, `iam.tf`, or other `.tf` files.
- **Prefer verified public modules with exact pins**: Call pinned public Registry modules (`version = "X.Y.Z"`) instead of hand-writing large groups of low-level resources.
- **No cross-root references**: One root cannot reference `resource.name` from a sibling root. Use aligned workspace-keyed variables, `data` lookups in `data.tf`, or `terraform_remote_state` outputs instead.
- **Only add domains the project needs**: Do not scaffold empty domain folders ahead of requirements.
