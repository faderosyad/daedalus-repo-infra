# Terraform deployment

The `networking/` directory is an independent Terraform root. It creates one VPC per workspace (with DNS support and hostnames enabled), two public subnets, two private subnets, an internet gateway, and a public route table in `ap-southeast-3`.

| Workspace | VPC CIDR | Public subnets (`3a` / `3b`) | Private subnets (`3a` / `3b`) |
| --- | --- | --- | --- |
| `dev` | `10.12.0.0/16` | `10.12.1.0/24` / `10.12.2.0/24` | `10.12.3.0/24` / `10.12.4.0/24` |
| `stg` | `10.13.0.0/16` | `10.13.1.0/24` / `10.13.2.0/24` | `10.13.3.0/24` / `10.13.4.0/24` |
| `prd` | `10.14.0.0/16` | `10.14.1.0/24` / `10.14.2.0/24` | `10.14.3.0/24` / `10.14.4.0/24` |

## Resource names, routing, and tags

- **VPC**: `faderosyad-vpc-[env]` (`enable_dns_support = true`, `enable_dns_hostnames = true`)
- **Internet gateway**: `faderosyad-igw-[env]`
- **Public subnets**: `faderosyad-public-[az]-[env]` (`Tier = public`, `map_public_ip_on_launch = true`)
- **Private subnets**: `faderosyad-private-[az]-[env]` (`Tier = private`, `map_public_ip_on_launch = false`)
- **Public route table**: `faderosyad-public-[env]` with `0.0.0.0/0` directed to `faderosyad-igw-[env]`, associated with both public subnets
- **Default tags**: `Project = "faderosyad-aws"`, `Environment = terraform.workspace`, `ManagedBy = "Terraform"`

Each workspace has its own VPC and non-overlapping CIDR range. Private subnets have no explicit route table, NAT gateway, VPC endpoints, or default internet route; private egress was not specified in the architecture context.

## Outputs

- `vpc_id` and `vpc_cidr`
- `public_subnet_ids` and `private_subnet_ids` (keyed by availability zone)
- `public_subnet_cidrs` and `private_subnet_cidrs` (keyed by availability zone)

## State, provider, and workspace setup

Terraform requires `>= 1.5.0` and currently declares `hashicorp/aws` with the range constraint `~> 6.0` (no `.terraform.lock.hcl` is committed in `networking/` yet).

Terraform state uses the shared GCS bucket `faderosyad-terraform-state` with the root-specific prefix `terraform/daedalus/ai-platform/project/faderosyad-aws/networking`. Authenticate through both your Google Cloud credentials chain (for remote state) and your intended AWS profile/credentials (no account ID guard is set in `providers.tf`). Do not put credentials in backend configuration or commit them.

Terraform workspaces isolate each environment under this prefix. Selecting `default` fails implicitly because `default` is absent from the `vpc_cidr` and `subnet_cidrs` maps (there is no explicit `precondition` check yet).

```sh
cd project/faderosyad-aws/Terraform/networking
terraform init
terraform workspace new dev # first time; otherwise: terraform workspace select dev
terraform workspace show
terraform plan
terraform apply
```

Repeat with `stg` and `prd` as needed. A workspace's maps select only that environment's subnet CIDRs and names.
