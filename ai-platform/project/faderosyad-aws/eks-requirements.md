# Requirement Doc: AWS EKS for `faderosyad-aws`

- **Project**: `faderosyad-aws`
- **Branch**: `feat/ai-platform/faderosyad-aws-eks`
- **Region**: `ap-southeast-3` (Jakarta)
- **Workspaces**: `dev`, `stg`, `prd`
- **Apply Order**: `Terraform/networking/` -> `Terraform/eks/` (`Terraform/s3/` remains independent)

## 1. Scope & Goals

Provision an Amazon EKS cluster per workspace (`dev`, `stg`, `prd`) in `ap-southeast-3` with worker nodes running in private subnets, outbound internet egress via a single NAT Gateway per environment, and the required EKS addons including EBS CSI Driver.

## 2. Guardrails & Guidelines

- Follow `ai-platform/AGENTS.md`, `ai-platform/docs/terraform-guidelines/code-guidelines.md`, and `ai-platform/docs/terraform-guidelines/project-structure.md`.
- **Execution guardrail**: Run `terraform fmt` on modified `.tf` files. Do **not** run live `terraform init`, `terraform workspace`, `terraform plan`, or `terraform apply` against cloud or remote state.
- **No cross-root resource references**: `Terraform/eks/` must discover the VPC and private subnets via AWS `data` sources (matching `faderosyad-vpc-<env>` and `Tier = private`).
- **Provider pinning**: Require Terraform `>= 1.5.0` and pin exact provider versions (`hashicorp/aws` = `6.75.0`, and `hashicorp/tls` = `4.0.6` if used for the OIDC thumbprint).
- **Default tags**: Keep `Project = "faderosyad-aws"`, `Environment = terraform.workspace`, and `ManagedBy = "Terraform"` in `provider "aws"`.

## 3. Changes to `Terraform/networking/`

Update the existing `networking/` root so private subnets have internet egress for EKS worker nodes and subnets carry EKS discovery tags:

1. **Single NAT Gateway & EIP (per workspace)**:
   - Create `aws_eip.nat` (`domain = "vpc"`, `Name = "faderosyad-nat-eip-${local.environment}"`, `depends_on = [aws_internet_gateway.main]`).
   - Create `aws_nat_gateway.main` in the first public subnet (`ap-southeast-3a`, i.e., `aws_subnet.public[var.availability_zones[0]].id`), tagged `Name = "faderosyad-nat-${local.environment}"`, `depends_on = [aws_internet_gateway.main]`.
2. **Private Route Table**:
   - Create `aws_route_table.private` (`Name = "faderosyad-private-${local.environment}"`) with default route `0.0.0.0/0` -> `aws_nat_gateway.main.id`.
   - Associate all private subnets (`aws_subnet.private`) with `aws_route_table.private` via `aws_route_table_association.private`.
3. **EKS Subnet Tags**:
   - Public subnets (`aws_subnet.public`): add `"kubernetes.io/role/elb" = "1"` and `"kubernetes.io/cluster/faderosyad-eks-${local.environment}" = "shared"`.
   - Private subnets (`aws_subnet.private`): add `"kubernetes.io/role/internal-elb" = "1"` and `"kubernetes.io/cluster/faderosyad-eks-${local.environment}" = "shared"`.
4. **Workspace Guard & Provider Pin**:
   - Add an explicit `lifecycle { precondition { ... } }` on `aws_vpc.main` rejecting unsupported workspaces (only `dev`, `stg`, `prd` allowed).
   - Pin `hashicorp/aws` to `"6.75.0"` in `networking/terraform.tf` (aligning with `s3/terraform.tf`).
5. **Outputs**:
   - Add `nat_gateway_id`, `nat_gateway_public_ip`, and `private_route_table_id` to `networking/outputs.tf`.

## 4. New Root: `Terraform/eks/`

Create an independent Terraform root at `ai-platform/project/faderosyad-aws/Terraform/eks/` with `terraform.tf`, `providers.tf`, `variables.tf`, `main.tf`, `iam.tf`, `addons.tf` (or keep cleanly organized), and `outputs.tf`.

### 4.1 Backend & Providers
- GCS remote state backend:
  - `bucket = "faderosyad-terraform-state"`
  - `prefix = "terraform/daedalus/ai-platform/project/faderosyad-aws/eks"` (lowercase, no trailing slash, no workspace suffix)
- `required_version = ">= 1.5.0"`
- `hashicorp/aws` pinned to `"6.75.0"`
- `hashicorp/tls` pinned to `"4.0.6"` (for OIDC provider thumbprint)

### 4.2 Network Discovery
- `data "aws_vpc" "main"` filtered by `tag:Name = "faderosyad-vpc-${local.environment}"`
- `data "aws_subnets" "private"` filtered by `vpc-id = data.aws_vpc.main.id` and `tag:Tier = "private"`

### 4.3 EKS Cluster (`aws_eks_cluster.main`)
- **Cluster Name**: `faderosyad-eks-${local.environment}`
- **Kubernetes Version**: `"1.37"` (configurable per workspace via map variable, defaulting to `"1.37"` for `dev`, `stg`, `prd`)
- **Upgrade Policy**: `support_type = "STANDARD"` (prevents unexpected Extended Support charges)
- **Workspace Guard**: `lifecycle { precondition { ... } }` on `aws_eks_cluster.main` rejecting `default` or any workspace not in `dev`, `stg`, `prd`
- **Access Config**:
  - `authentication_mode = "API_AND_CONFIG_MAP"`
  - `bootstrap_cluster_creator_admin_permissions = true`
- **VPC Config**:
  - `subnet_ids = data.aws_subnets.private.ids`
  - `endpoint_private_access = true`
  - `endpoint_public_access = true`
  - `public_access_cidrs` configurable per workspace (default `["0.0.0.0/0"]` with a clear variable comment advising IP restriction for `prd`)
- **Control Plane Logging**:
  - `enabled_cluster_log_types = ["api", "audit", "authenticator"]`
  - Explicit `aws_cloudwatch_log_group` at `/aws/eks/faderosyad-eks-${local.environment}/cluster` with `retention_in_days` per workspace (`dev = 7`, `stg = 14`, `prd = 30`) and `depends_on` from the cluster
- **Cluster IAM Role**: Trust `eks.amazonaws.com`, attach `arn:aws:iam::aws:policy/AmazonEKSClusterPolicy`

### 4.4 Managed Node Group (`aws_eks_node_group.main`)
- **Name**: `faderosyad-eks-ng-${local.environment}`
- **Subnets**: `data.aws_subnets.private.ids` (private subnets only)
- **AMI Type**: `AL2023_x86_64_STANDARD`
- **Update Config**: `max_unavailable = 1`
- **Lifecycle**: `ignore_changes = [scaling_config[0].desired_size]`
- **Per-workspace sizing** (via typed `map(object(...))` variable):

| Workspace | Instance Types | Capacity Type | Min | Desired | Max | Disk (GiB) |
| --- | --- | --- | --- | --- | --- | --- |
| `dev` | `["t3.medium"]` | `SPOT` | 1 | 2 | 3 | 20 |
| `stg` | `["t3.medium"]` | `SPOT` | 2 | 2 | 4 | 30 |
| `prd` | `["t3.large"]` | `ON_DEMAND` | 2 | 3 | 6 | 50 |

- **Node IAM Role**: Trust `ec2.amazonaws.com`, attach:
  - `arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy`
  - `arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy`
  - `arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly`

### 4.5 EKS Addons & IAM
Install all 5 managed EKS addons:
1. `vpc-cni` (`resolve_conflicts_on_create = "OVERWRITE"`, `resolve_conflicts_on_update = "PRESERVE"`)
2. `kube-proxy` (`resolve_conflicts_on_create = "OVERWRITE"`, `resolve_conflicts_on_update = "PRESERVE"`)
3. `eks-pod-identity-agent` (`resolve_conflicts_on_create = "OVERWRITE"`, `resolve_conflicts_on_update = "PRESERVE"`)
4. `coredns` (depends on `aws_eks_node_group.main`, `resolve_conflicts_on_create = "OVERWRITE"`, `resolve_conflicts_on_update = "PRESERVE"`)
5. `aws-ebs-csi-driver` (depends on `aws_eks_node_group.main`, `eks-pod-identity-agent`, and the EBS CSI Pod Identity association; `resolve_conflicts_on_create = "OVERWRITE"`, `resolve_conflicts_on_update = "PRESERVE"`)

**EBS CSI Driver IAM (EKS Pod Identity)**:
- Create `aws_iam_role.ebs_csi` trusting `pods.eks.amazonaws.com` with actions `sts:AssumeRole` and `sts:TagSession`.
- Attach `arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy`.
- Create `aws_eks_pod_identity_association.ebs_csi` for `namespace = "kube-system"`, `service_account = "ebs-csi-controller-sa"`.

**OIDC Provider (IRSA compatibility)**:
- Create `data.tls_certificate.eks` and `aws_iam_openid_connect_provider.main` using the cluster OIDC issuer URL.

### 4.6 Outputs (`Terraform/eks/outputs.tf`)
- `workspace`
- `cluster_name`, `cluster_arn`, `cluster_endpoint`, `cluster_version`, `cluster_security_group_id`
- `cluster_certificate_authority_data` (`sensitive = true`)
- `oidc_provider_arn`, `oidc_provider_url`
- `node_group_arn`, `node_group_status`
- `ebs_csi_role_arn`
- `configure_kubectl_command` (`aws eks update-kubeconfig --region ${var.region} --name ${aws_eks_cluster.main.name}`)

## 5. Documentation (`Terraform/README.md`)

Update `ai-platform/project/faderosyad-aws/Terraform/README.md` to document:
- Updated `networking/` resources (NAT GW, EIP, private route table, EKS subnet tags, new outputs, pinned `hashicorp/aws` `6.75.0`).
- New `eks/` root (architecture, node group table, addons, Pod Identity for EBS CSI, backend prefix, outputs, and deploy commands).
- Explicit apply order: `networking/` first, then `eks/`.

> Note: `project/faderosyad-aws/README.md` baseline sync will be completed by SRE Planner after SRE Reviewer signs off.
