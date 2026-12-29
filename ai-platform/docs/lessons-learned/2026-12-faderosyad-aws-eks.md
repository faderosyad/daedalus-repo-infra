# Lessons Learned: AWS EKS on `faderosyad-aws` (2026-12)

- **Project**: `faderosyad-aws` (`ap-southeast-3`, workspaces `dev`, `stg`, `prd`)
- **PR**: [#7](https://github.com/faderosyad/daedalus-repo-infra/pull/7)
- **Scope**: Added 1 NAT Gateway + private route table in `Terraform/networking/` and provisioned Amazon EKS (`1.37`) with private managed worker nodes and 5 addons in `Terraform/eks/`.

## Key Decisions & Why

1. **Private EKS nodes require private subnet egress (1 NAT Gateway)**
   - `Terraform/networking/` originally had no NAT Gateway or VPC Endpoints on private subnets.
   - EKS worker nodes in private subnets cannot register with the control plane or pull container images without egress.
   - **Decision**: Added 1 NAT Gateway (`ap-southeast-3a`) + private route table per workspace as a cost-conscious baseline, plus EKS subnet discovery tags (`kubernetes.io/role/elb`, `kubernetes.io/role/internal-elb`, `kubernetes.io/cluster/<name>`).

2. **Prefer pinned public Terraform Registry modules over hand-written boilerplate**
   - The first draft hand-wrote cluster, node group, IAM roles, OIDC provider, and addon resources across multiple files.
   - **Decision**: Revamped `Terraform/eks/` to use `terraform-aws-modules/eks/aws` (`21.31.0`) and `terraform-aws-modules/eks-pod-identity/aws` (`2.12.0`). Always confirm exact module input/output names against the Terraform Registry schema for the pinned version (for example, `eks` v21 uses `name`, `kubernetes_version`, and `addons`, whereas v20 used `cluster_name`, `cluster_version`, and `cluster_addons`).

3. **Exact version pinning for both modules and providers**
   - Loose constraints (`~>`) can introduce breaking changes or unexpected diffs on future runs.
   - **Decision**: Pin exact versions (`version = "X.Y.Z"`) for every provider (`aws 6.75.0`, `tls 4.0.6`, `time 0.14.2`) and module (`21.31.0`, `2.12.0`), and commit `.terraform.lock.hcl` in every root.

4. **Centralize all `data` sources in `data.tf`**
   - Scattering `data` blocks across `main.tf` and `iam.tf` makes external lookups harder to audit.
   - **Decision**: Keep every `data` block inside `data.tf` per root.

5. **Security hardening caught during peer review**
   - **Production API endpoint**: Default `prd` to `endpoint_public_access = false` (private-only API access) instead of `0.0.0.0/0`, while keeping `dev`/`stg` public+private for convenience.
   - **Pod Identity confused-deputy protection**: Scope the EBS CSI Pod Identity trust policy with `aws:SourceAccount` and `aws:SourceArn` (cluster ARN).
   - **Lockfiles without touching live state**: Generate `.terraform.lock.hcl` using `terraform providers lock` (for `linux_amd64`, `darwin_arm64`, `darwin_amd64`) without running live `terraform init` against remote state or leaving `.terraform/` behind.

6. **Keep project folders clean of ephemeral task docs**
   - Point-in-time requirement docs (`*-requirements.md`) and review logs (`review.md`) should not stay in `project/<project-name>/` after implementation.
   - **Decision**: Remove temporary requirement docs once implemented and distill durable decisions here in `docs/lessons-learned/`, while `project/<project-name>/README.md` stays the single live architecture baseline.

## Checklist for Future Cloud / Kubernetes Tasks

- Check existing `networking/` egress (NAT GW / VPC Endpoints) before placing private compute or clusters.
- Verify latest supported cloud/Kubernetes versions and exact Terraform Registry module schemas before writing requirements.
- Start directly with pinned public modules, centralized `data.tf`, exact provider pins, and `terraform_data.workspace_guard` when primary resources live in a module.
- Default `prd` endpoints to private-only and scope IAM/Pod Identity trust policies with `aws:SourceAccount` and `aws:SourceArn`.
