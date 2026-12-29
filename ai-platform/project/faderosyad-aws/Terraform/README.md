# Terraform deployment

Each directory under `Terraform/` (`networking/`, `eks/`, and `s3/`) is an independent Terraform root with its own GCS backend prefix and workspace state.

## Apply order

1. `networking/` — provisions the VPC, subnets, NAT gateway, route tables, and EKS subnet discovery tags.
2. `eks/` — discovers the VPC and private subnets via AWS `data` sources in `data.tf`, so `networking/` must be applied first for the target workspace.
3. `s3/` — independent of `networking/` and `eks/`; can be applied in any order.

## `networking/`

Creates one VPC per workspace (with DNS support and hostnames enabled), two public subnets, two private subnets, an internet gateway, a single NAT gateway with EIP in `ap-southeast-3a`, public and private route tables, and EKS subnet discovery tags in `ap-southeast-3`.

| Workspace | VPC CIDR | Public subnets (`3a` / `3b`) | Private subnets (`3a` / `3b`) |
| --- | --- | --- | --- |
| `dev` | `10.12.0.0/16` | `10.12.1.0/24` / `10.12.2.0/24` | `10.12.3.0/24` / `10.12.4.0/24` |
| `stg` | `10.13.0.0/16` | `10.13.1.0/24` / `10.13.2.0/24` | `10.13.3.0/24` / `10.13.4.0/24` |
| `prd` | `10.14.0.0/16` | `10.14.1.0/24` / `10.14.2.0/24` | `10.14.3.0/24` / `10.14.4.0/24` |

### Resource names, routing, and tags

- **VPC**: `faderosyad-vpc-[env]` (`enable_dns_support = true`, `enable_dns_hostnames = true`)
- **Internet gateway**: `faderosyad-igw-[env]`
- **NAT gateway & EIP**: `faderosyad-nat-[env]` in `ap-southeast-3a` with `faderosyad-nat-eip-[env]` (`domain = "vpc"`)
- **Public subnets**: `faderosyad-public-[az]-[env]` (`Tier = public`, `map_public_ip_on_launch = true`, `kubernetes.io/role/elb = "1"`, `kubernetes.io/cluster/faderosyad-eks-[env] = "shared"`)
- **Private subnets**: `faderosyad-private-[az]-[env]` (`Tier = private`, `map_public_ip_on_launch = false`, `kubernetes.io/role/internal-elb = "1"`, `kubernetes.io/cluster/faderosyad-eks-[env] = "shared"`)
- **Public route table**: `faderosyad-public-[env]` with `0.0.0.0/0` directed to `faderosyad-igw-[env]`, associated with both public subnets
- **Private route table**: `faderosyad-private-[env]` with `0.0.0.0/0` directed to `faderosyad-nat-[env]`, associated with both private subnets
- **Default tags**: `Project = "faderosyad-aws"`, `Environment = terraform.workspace`, `ManagedBy = "Terraform"`

Each workspace has its own VPC, non-overlapping CIDR range, and single NAT gateway in `ap-southeast-3a` for private subnet outbound egress.

### Outputs

- `vpc_id` and `vpc_cidr`
- `public_subnet_ids` and `private_subnet_ids` (keyed by availability zone)
- `public_subnet_cidrs` and `private_subnet_cidrs` (keyed by availability zone)
- `nat_gateway_id` and `nat_gateway_public_ip`
- `private_route_table_id`

## `eks/`

Provisions one Amazon EKS cluster per workspace in `ap-southeast-3` using exact-pinned public Terraform Registry modules and centralized data lookups in `data.tf`:

- `terraform-aws-modules/eks/aws` pinned to **`21.31.0`**
- `terraform-aws-modules/eks-pod-identity/aws` pinned to **`2.12.0`**

The root discovers the target VPC (`tag:Name = "faderosyad-vpc-[env]"`) and private subnets (`tag:Tier = "private"`) using `data` blocks centralized in `Terraform/eks/data.tf` (no cross-root state references).

### Cluster settings

- **Cluster name**: `faderosyad-eks-[env]`
- **Kubernetes version**: `1.37` (configurable per workspace via `cluster_version`)
- **Upgrade policy**: `support_type = "STANDARD"`
- **Authentication**: `authentication_mode = "API_AND_CONFIG_MAP"`, `enable_cluster_creator_admin_permissions = true`
- **API endpoints**: `endpoint_private_access = true` in all workspaces. `endpoint_public_access` defaults to `true` in `dev`/`stg` (`endpoint_public_access_cidrs = ["0.0.0.0/0"]`; restrict to trusted operator/VPN IPs where possible) and `false` (private-only) in `prd` (`endpoint_public_access_cidrs = []`). Override both variables if an approved operator/VPN CIDR path requires public access in `prd`.
- **Secrets encryption**: `terraform-aws-modules/eks/aws` creates a KMS key for EKS secrets encryption by default (`create_kms_key = true`).
- **Control plane logging**: `api`, `audit`, `authenticator` to a module-managed CloudWatch log group (retention: `7` days `dev`, `14` days `stg`, `30` days `prd`).
- **IRSA**: Enabled (`enable_irsa = true`) for OIDC provider compatibility alongside EKS Pod Identity.

### Managed node group (`faderosyad-eks-ng-[env]`)

Managed via `eks_managed_node_groups.main` in private subnets only using `AL2023_x86_64_STANDARD`, `use_name_prefix = false`, and `update_config = { max_unavailable = 1 }`.

| Workspace | Instance types | Capacity type | Min | Desired | Max | Disk (GiB) |
| --- | --- | --- | --- | --- | --- | --- |
| `dev` | `["t3.medium"]` | `SPOT` | 1 | 2 | 3 | 20 |
| `stg` | `["t3.medium"]` | `SPOT` | 2 | 2 | 4 | 30 |
| `prd` | `["t3.large"]` | `ON_DEMAND` | 2 | 3 | 6 | 50 |

### Managed addons and EBS CSI Pod Identity

All addons are managed inside `module "eks"` with `most_recent = true`, `resolve_conflicts_on_create = "OVERWRITE"`, and `resolve_conflicts_on_update = "PRESERVE"`:

- `vpc-cni` (`before_compute = true`)
- `kube-proxy` (`before_compute = true`)
- `eks-pod-identity-agent` (`before_compute = true`)
- `coredns`
- `aws-ebs-csi-driver`

EBS CSI Driver uses `module "ebs_csi_pod_identity"` (`terraform-aws-modules/eks-pod-identity/aws` `2.12.0`):
- IAM role name: `faderosyad-eks-ebs-csi-[env]` (`use_name_prefix = false`)
- Policy: `attach_aws_ebs_csi_policy = true`
- Trust policy conditions: `StringEquals` on `aws:SourceAccount` and `aws:SourceArn` scoped to `arn:<partition>:eks:ap-southeast-3:<account-id>:cluster/faderosyad-eks-[env]`
- Association: namespace `kube-system`, service account `ebs-csi-controller-sa`

### Outputs

- `workspace`
- `cluster_name`, `cluster_arn`, `cluster_endpoint`, `cluster_version`, `cluster_security_group_id`
- `cluster_certificate_authority_data` (sensitive)
- `oidc_provider_arn`, `oidc_provider_url`
- `node_group_arn`, `node_group_status`
- `ebs_csi_role_arn`
- `configure_kubectl_command`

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

> **Private subnet note:** Private subnets now have outbound internet egress via the single NAT gateway in `networking/`. Consider adding an S3 Gateway VPC Endpoint later to keep S3 traffic inside the AWS backbone and avoid NAT data transfer charges.

### Outputs

- `workspace`
- `bucket_name`
- `bucket_arn`
- `bucket_regional_domain_name`

## State, provider, module, and workspace setup

Terraform requires `>= 1.5.0`. All provider and module versions are exact-pinned (`version = "X.Y.Z"`).

| Root | Pinned providers | Pinned modules | Lockfile |
| --- | --- | --- | --- |
| `networking/` | `hashicorp/aws = 6.75.0` | None | `.terraform.lock.hcl` committed |
| `eks/` | `hashicorp/aws = 6.75.0`, `hashicorp/tls = 4.0.6`, `hashicorp/time = 0.14.2` | `terraform-aws-modules/eks/aws = 21.31.0`, `terraform-aws-modules/eks-pod-identity/aws = 2.12.0` | `.terraform.lock.hcl` committed |
| `s3/` | `hashicorp/aws = 6.75.0` | None | `.terraform.lock.hcl` committed |

Terraform state uses the shared GCS bucket `faderosyad-terraform-state` with a root-specific prefix:

| Root | Backend prefix |
| --- | --- |
| `networking/` | `terraform/daedalus/ai-platform/project/faderosyad-aws/networking` |
| `eks/` | `terraform/daedalus/ai-platform/project/faderosyad-aws/eks` |
| `s3/` | `terraform/daedalus/ai-platform/project/faderosyad-aws/s3` |

Authenticate through both your Google Cloud credentials chain (for remote state) and your intended AWS profile/credentials (no account ID guard is set in `providers.tf`). Do not put credentials in backend configuration or commit them.

Terraform workspaces (`dev`, `stg`, `prd`) isolate each environment under each prefix.

- `networking/` enforces an explicit `lifecycle { precondition { ... } }` on `aws_vpc.main`.
- `eks/` enforces an explicit `lifecycle { precondition { ... } }` on `terraform_data.workspace_guard` (referenced via `depends_on` by `module "eks"`).
- `s3/` enforces an explicit `lifecycle { precondition { ... } }` on `aws_s3_bucket.main`.

All three reject `default` and any workspace other than `dev`, `stg`, or `prd`.

### Deploy `networking/` (apply first)

```sh
cd project/faderosyad-aws/Terraform/networking
terraform init
terraform workspace new dev # first time; otherwise: terraform workspace select dev
terraform workspace show
terraform plan
terraform apply
```

### Deploy `eks/` (apply after `networking/`)

```sh
cd project/faderosyad-aws/Terraform/eks
terraform init
terraform workspace new dev # first time; otherwise: terraform workspace select dev
terraform workspace show
terraform plan
terraform apply
```

### Deploy `s3/` (independent)

```sh
cd project/faderosyad-aws/Terraform/s3
terraform init
terraform workspace new dev # first time; otherwise: terraform workspace select dev
terraform workspace show
terraform plan
terraform apply
```

Repeat with `stg` and `prd` as needed. A workspace's maps select only that environment's resource names and settings.
