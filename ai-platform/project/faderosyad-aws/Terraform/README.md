# Terraform deployment

Each directory under `Terraform/` (`networking/` and `s3/`) is an independent Terraform root with its own GCS backend prefix and workspace state.

## `networking/`

Creates one VPC per workspace (with DNS support and hostnames enabled), two public subnets, two private subnets, an internet gateway, and a public route table in `ap-southeast-3`.

| Workspace | VPC CIDR | Public subnets (`3a` / `3b`) | Private subnets (`3a` / `3b`) |
| --- | --- | --- | --- |
| `dev` | `10.12.0.0/16` | `10.12.1.0/24` / `10.12.2.0/24` | `10.12.3.0/24` / `10.12.4.0/24` |
| `stg` | `10.13.0.0/16` | `10.13.1.0/24` / `10.13.2.0/24` | `10.13.3.0/24` / `10.13.4.0/24` |
| `prd` | `10.14.0.0/16` | `10.14.1.0/24` / `10.14.2.0/24` | `10.14.3.0/24` / `10.14.4.0/24` |

### Resource names, routing, and tags

- **VPC**: `faderosyad-vpc-[env]` (`enable_dns_support = true`, `enable_dns_hostnames = true`)
- **Internet gateway**: `faderosyad-igw-[env]`
- **Public subnets**: `faderosyad-public-[az]-[env]` (`Tier = public`, `map_public_ip_on_launch = true`)
- **Private subnets**: `faderosyad-private-[az]-[env]` (`Tier = private`, `map_public_ip_on_launch = false`)
- **Public route table**: `faderosyad-public-[env]` with `0.0.0.0/0` directed to `faderosyad-igw-[env]`, associated with both public subnets
- **Default tags**: `Project = "faderosyad-aws"`, `Environment = terraform.workspace`, `ManagedBy = "Terraform"`

Each workspace has its own VPC and non-overlapping CIDR range. Private subnets have no explicit route table, NAT gateway, VPC endpoints, or default internet route; private egress was not specified in the architecture context.

### Outputs

- `vpc_id` and `vpc_cidr`
- `public_subnet_ids` and `private_subnet_ids` (keyed by availability zone)
- `public_subnet_cidrs` and `private_subnet_cidrs` (keyed by availability zone)

## `s3/`

Creates one private S3 bucket per workspace in `ap-southeast-3`.

| Workspace | Bucket name | Versioning | Object expiration | Abort incomplete multipart uploads |
| --- | --- | --- | --- | --- |
| `dev` | `faderosyad-bucket-openbot-dev` | `Disabled` | `3` days | `7` days |
| `stg` | `faderosyad-bucket-openbot-stg` | `Disabled` | `7` days | `7` days |
| `prd` | `faderosyad-bucket-openbot-prd` | `Enabled` | None | `7` days |

### Security controls and tags

- **Bucket protection**: `force_destroy = false` and `Name = "faderosyad-bucket-openbot-[env]"`
- **Public access block**: all four block/ignore/restrict flags set to `true`
- **Ownership controls**: `BucketOwnerEnforced` (ACLs disabled)
- **Server-side encryption**: `SSE-S3` (`AES256`, no `bucket_key_enabled`)
- **Transport policy**: bucket policy explicitly denies requests where `aws:SecureTransport` is `"false"` (HTTPS-only)
- **Lifecycle rules**: `filter {}` rule blocks; dynamic `expire-objects` rule when `expiration_days` is non-null, plus `abort-incomplete-multipart-uploads` after `7` days in all workspaces
- **Default tags**: `Project = "faderosyad-aws"`, `Environment = terraform.workspace`, `ManagedBy = "Terraform"`

> **Private subnet note:** Private subnets in `networking/` do not have a NAT gateway yet. Workloads running in private subnets will need an S3 Gateway VPC Endpoint later to reach these buckets privately.

### Outputs

- `workspace`
- `bucket_name`
- `bucket_arn`
- `bucket_regional_domain_name`

## State, provider, and workspace setup

Terraform requires `>= 1.5.0`.

- `networking/` currently declares `hashicorp/aws` with the range constraint `~> 6.0` (no `.terraform.lock.hcl` is committed in `networking/` yet).
- `s3/` pins `hashicorp/aws` to `6.75.0` and includes `.terraform.lock.hcl`.

Terraform state uses the shared GCS bucket `faderosyad-terraform-state` with a root-specific prefix:

| Root | Backend prefix |
| --- | --- |
| `networking/` | `terraform/daedalus/ai-platform/project/faderosyad-aws/networking` |
| `s3/` | `terraform/daedalus/ai-platform/project/faderosyad-aws/s3` |

Authenticate through both your Google Cloud credentials chain (for remote state) and your intended AWS profile/credentials (no account ID guard is set in `providers.tf`). Do not put credentials in backend configuration or commit them.

Terraform workspaces (`dev`, `stg`, `prd`) isolate each environment under each prefix.

- In `networking/`, selecting `default` fails implicitly because `default` is absent from the `vpc_cidr` and `subnet_cidrs` maps (there is no explicit `precondition` check yet).
- In `s3/`, a `precondition` on `aws_s3_bucket.main` explicitly rejects `default` and any workspace other than `dev`, `stg`, or `prd`.

### Deploy `networking/`

```sh
cd project/faderosyad-aws/Terraform/networking
terraform init
terraform workspace new dev # first time; otherwise: terraform workspace select dev
terraform workspace show
terraform plan
terraform apply
```

### Deploy `s3/`

```sh
cd project/faderosyad-aws/Terraform/s3
terraform init
terraform workspace new dev # first time; otherwise: terraform workspace select dev
terraform workspace show
terraform plan
terraform apply
```

Repeat with `stg` and `prd` as needed. A workspace's maps select only that environment's resource names and settings.
