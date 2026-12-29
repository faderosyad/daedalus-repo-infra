# Terraform Guidelines

This guide reflects the actual AWS (`faderosyad-aws`) and GCP (`GCP-Test-Project`) implementations in this repository. Agents should read this alongside [project-structure.md](project-structure.md) and the target project's `project/<project-name>/README.md` before planning, writing, or reviewing Terraform.

## Core Conventions

- **Use official public providers** (`hashicorp/aws`, `hashicorp/google`) where possible.
- **Prefer public verified modules**: Always prefer official or widely trusted public Terraform Registry modules (for example, `terraform-aws-modules/eks/aws`, `terraform-aws-modules/eks-pod-identity/aws`) instead of hand-writing large sets of low-level resources when a well-maintained module fits the domain.
- **Pin exact provider and module versions**: Require Terraform `>= 1.5.0` and pin exact versions (`version = "X.Y.Z"`, never loose ranges like `~>`) for **both** providers (for example, `6.75.0` for AWS, `6.30.0` for GCP) and modules (for example, `21.31.0` for EKS) to minimize unexpected update impact. Keep `.terraform.lock.hcl` committed in each root.
- **Centralize data sources in `data.tf`**: Put all `data` blocks in `data.tf` inside each root instead of scattering them across `main.tf`, `iam.tf`, or other files.
- **Format every change**: Run `terraform fmt` after editing `.tf` files.
- **Isolate roots by domain**: Keep one independent Terraform root per resource domain under `project/<project-name>/Terraform/`.
- **No cross-root resource references**: Share values across roots using aligned workspace-keyed variables, `data` source lookups in `data.tf`, or `terraform_remote_state` outputs.
- **Keep tightly coupled resources together** in one root (for example, VPC, subnets, IGW, NAT gateway, and route tables stay in `networking/`).
- **Keep docs in sync**: Document apply order, backend prefixes, module/provider versions, outputs, and workspace commands in `project/<project-name>/Terraform/README.md` whenever roots, names, or dependencies change.

## Variables & Environment Lookups

Separate shared settings from environment-specific settings in each root's `variables.tf`:

- **Shared values** (same in every workspace): use single-value typed variables (for example `region`, `zone`, `abort_incomplete_multipart_upload_days`).
- **Environment-specific values** (differ per environment): use `map(...)` variables keyed by workspace name (`dev`, `stg`, `prd`). Include keys **only** for environments defined in the project's requirements (do not invent `stg` if the project only uses `dev` and `prd`).
- Keep environment keys and shared values (like `project_id` or CIDRs) aligned across sibling roots.

Look up per-environment values with `terraform.workspace`:

```hcl
# Direct lookup (fails if workspace key is missing)
project = var.project_id[terraform.workspace]

# Lookup in locals + explicit workspace guard (preferred pattern, see AWS s3/)
locals {
  environment = terraform.workspace
  bucket_name = lookup(var.bucket_name, local.environment, null)
}
```

### Guard Against the `default` Workspace

Never treat the `default` workspace as an environment. Prefer an explicit `lifecycle` `precondition` on the root's primary resource (as used in `faderosyad-aws/Terraform/s3/main.tf`), or on a `terraform_data.workspace_guard` resource when the root delegates primary resources to a `module` block:

```hcl
resource "terraform_data" "workspace_guard" {
  lifecycle {
    precondition {
      condition     = contains(keys(var.node_group_config), local.environment)
      error_message = "Workspace '${local.environment}' is not supported. Select one of: dev, stg, prd."
    }
  }
}
```

## Workspaces & Execution Flow

Each resource-domain directory has its own GCS backend prefix, so workspaces are managed **separately inside each root**.

Standard operator flow (run per root, per environment):

```sh
cd project/<project-name>/Terraform/<resource-domain>
terraform init
terraform workspace new dev      # first time in this root
# Otherwise: terraform workspace select dev
terraform workspace show
terraform plan
terraform apply
```

Follow the project's documented apply order:
- **GCP (`GCP-Test-Project`)**: `project/` -> `networking/` -> `pritunl-vpn/` and `haproxy/` (both look up the existing VPC/subnet via `data` sources). `gcs/` can run anytime after `project/`.
- **AWS (`faderosyad-aws`)**: `networking/` -> `eks/`; `s3/` is independent.

## Remote State (Shared GCS Backend)

Both AWS and GCP projects store Terraform state in the pre-provisioned shared GCS bucket `faderosyad-terraform-state`. Do not recreate, move, or make the bucket environment-specific.

```hcl
backend "gcs" {
  bucket = "faderosyad-terraform-state"
  prefix = "terraform/daedalus/ai-platform/project/<project-slug>/<resource-domain>"
}
```

- Use lowercase slugs for `<project-slug>` and `<resource-domain>`, with no trailing slash.
- Every root must have its own unique `prefix`.
- **Do not** append a workspace name to `prefix`; Terraform automatically stores separate state objects for each non-default workspace.
- Authenticate to GCS through standard Google Application Default Credentials. Never commit credentials or put them in backend blocks.
- Treat any bucket or prefix change as a state migration: inspect existing state first and use `terraform init -migrate-state`. Use `-reconfigure` only when pointing at an already-correct backend without migrating state.

## Provider-Specific Rules

### AWS (`faderosyad-aws`)
- Configure `provider "aws"` with `region = var.region` and `default_tags`:
  - `Project = "<project-name>"`
  - `Environment = terraform.workspace`
  - `ManagedBy = "Terraform"`
- Authenticate with the intended AWS profile/credentials via environment or CLI config. Never hardcode credentials in `.tf` files.
- S3 security baseline: `force_destroy = false`, all four public access blocks enabled, `BucketOwnerEnforced` ownership (ACLs disabled), `SSE-S3` (`AES256`) encryption, and a bucket policy denying non-HTTPS requests (`aws:SecureTransport = "false"`).

### GCP (`GCP-Test-Project`)
- Keep the Google provider's bootstrap `project` and `region` fixed in `providers.tf` (`project = "fade-personal-project"`, `region = "asia-southeast2"`). Do **not** derive these defaults from `terraform.workspace`.
- Set `project = var.project_id[terraform.workspace]` explicitly on every managed resource and data source.
- Manage each `google_project_service` API in a single root (currently `project/`), never across multiple roots/states.
- Label resources consistently with `environment = terraform.workspace` and `purpose = "<resource-domain>"`.

## Agent Guardrails

- Agents plan, write, format (`terraform fmt`), generate provider lock files safely when needed (`terraform providers lock`), and review Terraform files and READMEs.
- The **owner** runs live `terraform init`, `terraform workspace ...`, `terraform plan`, and `terraform apply` commands manually against cloud and remote state.
- Before handing off, verify every variable map matches the project's documented environments, all `data` blocks live in `data.tf`, all providers and modules use exact version pins, every root has a unique backend prefix, and `Terraform/README.md` matches the actual layout and apply order.
