# Requirement Doc: AWS EKS for `faderosyad-aws` (Rev 2 — Public Modules & `data.tf`)

- **Project**: `faderosyad-aws`
- **Branch**: `feat/ai-platform/faderosyad-aws-eks`
- **Region**: `ap-southeast-3` (Jakarta)
- **Workspaces**: `dev`, `stg`, `prd`
- **Apply Order**: `Terraform/networking/` -> `Terraform/eks/` (`Terraform/s3/` remains independent)

## 1. Scope & Goals

Provision an Amazon EKS cluster per workspace (`dev`, `stg`, `prd`) in `ap-southeast-3` with worker nodes running in private subnets, outbound internet egress via a single NAT Gateway per environment, and the required EKS addons including EBS CSI Driver.

**Revision 2 changes (owner directive)**:
1. Centralize **all** `data` blocks in `data.tf` (no `data` sources scattered in `main.tf`, `iam.tf`, etc.).
2. Revamp `Terraform/eks/` to use public Terraform Registry modules instead of hand-written low-level IAM/cluster/node-group/addon resources.
3. Pin **exact** versions (`version = "X.Y.Z"`) for all providers and modules.

## 2. Guardrails & Guidelines

- Follow `ai-platform/AGENTS.md`, `ai-platform/docs/terraform-guidelines/code-guidelines.md`, and `ai-platform/docs/terraform-guidelines/project-structure.md`.
- **Execution guardrail**: Run `terraform fmt` on modified `.tf` files and `terraform providers lock` (for lockfiles only, no `.terraform/` directory left behind). Do **not** run live `terraform init`, `terraform workspace`, `terraform plan`, or `terraform apply` against cloud or remote state.
- **No cross-root resource references**: `Terraform/eks/` discovers the VPC and private subnets via `data` blocks in `data.tf`.
- **Default tags**: Keep `Project = "faderosyad-aws"`, `Environment = terraform.workspace`, and `ManagedBy = "Terraform"` in `provider "aws"`.

## 3. `Terraform/networking/` (Already Implemented)

Keep the approved `Terraform/networking/` implementation intact (1 NAT Gateway + EIP in `ap-southeast-3a`, private route table + associations, EKS subnet tags, workspace precondition guard, pinned `hashicorp/aws = "6.75.0"`, committed `.terraform.lock.hcl`, and outputs). Confirm no `data` blocks exist outside `data.tf` (none are used in `networking/`).

## 4. Revamped Root: `Terraform/eks/`

Replace the hand-written resources in `ai-platform/project/faderosyad-aws/Terraform/eks/` (removing obsolete `iam.tf` and `addons.tf`) with a clean, module-based layout:
- `terraform.tf`
- `providers.tf`
- `variables.tf`
- `data.tf` (all `data` blocks live here)
- `main.tf` (locals, `terraform_data.workspace_guard`, `module "eks"`, and `module "ebs_csi_pod_identity"`)
- `outputs.tf`
- `.terraform.lock.hcl`

### 4.1 Backend & Exact Provider Pins (`terraform.tf`, `providers.tf`)
- GCS remote state backend:
  - `bucket = "faderosyad-terraform-state"`
  - `prefix = "terraform/daedalus/ai-platform/project/faderosyad-aws/eks"`
- `required_version = ">= 1.5.0"`
- Exact provider pins (matching `terraform-aws-modules/eks/aws` `21.31.0` dependencies):
  - `hashicorp/aws` = `"6.75.0"`
  - `hashicorp/tls` = `"4.0.6"`
  - `hashicorp/time` = `"0.14.2"`
- Regenerate `.terraform.lock.hcl` with `terraform providers lock -platform=linux_amd64 -platform=darwin_arm64 -platform=darwin_amd64` so all three pinned providers (`aws`, `tls`, `time`) are locked, with no `.terraform/` directory left behind.

### 4.2 Centralized Data Sources (`data.tf`)
Place **every** `data` block in `Terraform/eks/data.tf`:
- `data "aws_caller_identity" "current" {}`
- `data "aws_partition" "current" {}`
- `data "aws_vpc" "main"` filtered by `tag:Name = "faderosyad-vpc-${local.environment}"`
- `data "aws_subnets" "private"` filtered by `vpc-id = data.aws_vpc.main.id` and `tag:Tier = "private"`

### 4.3 Workspace Guard (`main.tf`)
Because `module` blocks do not support `lifecycle { precondition }`, include:
- `resource "terraform_data" "workspace_guard"` with `lifecycle { precondition { ... } }` validating `local.valid_workspace` (`dev`, `stg`, `prd` only; rejects `default` or any unknown workspace).

### 4.4 EKS Cluster Module (`module "eks"` in `main.tf`)
- **Module**: `terraform-aws-modules/eks/aws`
- **Pinned Version**: `"21.31.0"` (exact pin, AWS provider v6 compatible)
- **Verified v21.31.0 Inputs**:
  - `name = local.cluster_name` (`faderosyad-eks-${local.environment}`)
  - `kubernetes_version = local.cluster_version` (default `"1.37"` for `dev`, `stg`, `prd`)
  - `upgrade_policy = { support_type = "STANDARD" }`
  - `authentication_mode = "API_AND_CONFIG_MAP"`
  - `enable_cluster_creator_admin_permissions = true`
  - `enable_irsa = true`
  - `vpc_id = data.aws_vpc.main.id`
  - `subnet_ids = data.aws_subnets.private.ids`
  - `endpoint_private_access = true`
  - `endpoint_public_access = local.endpoint_public_access` (`dev = true`, `stg = true`, `prd = false`)
  - `endpoint_public_access_cidrs = local.endpoint_public_access ? local.public_access_cidrs : []` (`dev`/`stg` default `["0.0.0.0/0"]` with restriction note; `prd = []`)
  - `enabled_log_types = ["api", "audit", "authenticator"]`
  - `create_cloudwatch_log_group = true`
  - `cloudwatch_log_group_retention_in_days = local.log_retention_days` (`dev = 7`, `stg = 14`, `prd = 30`)
  - `addons`:
    - `vpc-cni = { before_compute = true, most_recent = true, resolve_conflicts_on_create = "OVERWRITE", resolve_conflicts_on_update = "PRESERVE" }`
    - `kube-proxy = { before_compute = true, most_recent = true, resolve_conflicts_on_create = "OVERWRITE", resolve_conflicts_on_update = "PRESERVE" }`
    - `eks-pod-identity-agent = { before_compute = true, most_recent = true, resolve_conflicts_on_create = "OVERWRITE", resolve_conflicts_on_update = "PRESERVE" }`
    - `coredns = { most_recent = true, resolve_conflicts_on_create = "OVERWRITE", resolve_conflicts_on_update = "PRESERVE" }`
    - `aws-ebs-csi-driver = { most_recent = true, resolve_conflicts_on_create = "OVERWRITE", resolve_conflicts_on_update = "PRESERVE" }`
  - `eks_managed_node_groups`:
    - `main` with `name = "faderosyad-eks-ng-${local.environment}"`, `use_name_prefix = false`, `ami_type = "AL2023_x86_64_STANDARD"`, `update_config = { max_unavailable = 1 }`, and per-workspace sizing:

| Workspace | Instance Types | Capacity Type | Min | Desired | Max | Disk (GiB) |
| --- | --- | --- | --- | --- | --- | --- |
| `dev` | `["t3.medium"]` | `SPOT` | 1 | 2 | 3 | 20 |
| `stg` | `["t3.medium"]` | `SPOT` | 2 | 2 | 4 | 30 |
| `prd` | `["t3.large"]` | `ON_DEMAND` | 2 | 3 | 6 | 50 |

### 4.5 EBS CSI Pod Identity Module (`module "ebs_csi_pod_identity"` in `main.tf`)
- **Module**: `terraform-aws-modules/eks-pod-identity/aws`
- **Pinned Version**: `"2.12.0"` (exact pin, AWS provider v6 compatible)
- **Verified v2.12.0 Inputs**:
  - `name = "faderosyad-eks-ebs-csi-${local.environment}"`
  - `use_name_prefix = false`
  - `attach_aws_ebs_csi_policy = true`
  - `trust_policy_conditions` with `StringEquals` on:
    - `aws:SourceAccount` = `[data.aws_caller_identity.current.account_id]`
    - `aws:SourceArn` = `["arn:${data.aws_partition.current.partition}:eks:${var.region}:${data.aws_caller_identity.current.account_id}:cluster/${local.cluster_name}"]`
  - `associations`:
    - `ebs_csi = { cluster_name = module.eks.cluster_name, namespace = "kube-system", service_account = "ebs-csi-controller-sa" }`

### 4.6 Outputs (`Terraform/eks/outputs.tf`)
Expose using the module outputs (`module.eks.*`, `module.ebs_csi_pod_identity.*`):
- `workspace`
- `cluster_name`, `cluster_arn`, `cluster_endpoint`, `cluster_version`, `cluster_security_group_id`
- `cluster_certificate_authority_data` (`sensitive = true`)
- `oidc_provider_arn`, `oidc_provider_url` (`module.eks.cluster_oidc_issuer_url`)
- `node_group_arn` (`module.eks.eks_managed_node_groups["main"].node_group_arn`), `node_group_status` (`module.eks.eks_managed_node_groups["main"].node_group_status`)
- `ebs_csi_role_arn` (`module.ebs_csi_pod_identity.iam_role_arn`)
- `configure_kubectl_command` (`aws eks update-kubeconfig --region ${var.region} --name ${module.eks.cluster_name}`)

## 5. Documentation (`Terraform/README.md`)

Update `ai-platform/project/faderosyad-aws/Terraform/README.md` to reflect:
- `Terraform/eks/` now uses pinned public modules (`terraform-aws-modules/eks/aws` `21.31.0` and `terraform-aws-modules/eks-pod-identity/aws` `2.12.0`), centralized `data.tf`, and pinned providers (`aws 6.75.0`, `tls 4.0.6`, `time 0.14.2`).
- Note that `terraform-aws-modules/eks/aws` also creates a KMS key for EKS secrets encryption by default (`create_kms_key = true`).
