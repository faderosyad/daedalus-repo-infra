# Terraform Guidelines

## Terraform Convention
- Always use public provider as possible
- Always pin down the version of the resources that will be use
- After finish the terraform file, always run `terraform fmt` to tidy up its formatting
- Keep Terraform code organized by resource domain under each project's `Terraform/` directory. Use a separate root directory for each independently managed domain, such as `project/`, `networking/`, and `gcs/`.
- Each domain directory is an independent Terraform root with its own `main.tf`, `variables.tf`, `providers.tf`, `terraform.tf`, outputs as needed, provider lock file, and unique GCS backend prefix.
- Networking is a grouping exception: keep tightly coupled network resources such as the VPC and its subnets together in one `networking/` root. Do not split those resources into separate roots just because they are different resource types.
- Keep resources in their owning domain. A Terraform root cannot directly reference resource addresses from a sibling root. Exchange values through explicitly declared inputs or, when appropriate, a `terraform_remote_state` output; never write cross-root references such as `google_project.project...` unless that resource is declared in the same root.
- Where roots use the same environment-specific values, keep their workspace-keyed maps consistent. Make dependencies between roots explicit in documentation and apply order (for example, create the project before networking and GCS resources that target it).
- Prefer each root to own the API services needed by its resources, unless project-level API management is intentionally centralized in the `project/` root. Do not manage the same `google_project_service` resource from multiple roots/states.
- Update project and domain READMEs when changing the root layout, resource names, outputs, backend prefixes, or operational order.
- Isolate each environment with a Terraform workspace. A plan or apply in one workspace must target only that workspace's environment.
- Before planning, inspect the active workspace with `terraform workspace show`; select the intended `dev`, `stg`, or `prd` workspace first. Do not assume the default workspace is an environment.
- For values that differ by environment, use typed Terraform variables keyed by workspace name (for example `project_id[terraform.workspace]`, `project_name[terraform.workspace]`, and `subnet_cidr[terraform.workspace]`). Keep shared values such as region in ordinary single-value variables.
- Keep environment keys consistent across related variable maps and the workspaces. Add values only for environments included in that project's requirements; do not invent staging resources just because `stg` is a standard environment name.
- Document workspace selection and the active-workspace effect in the Terraform README. Run the plan only after selecting the intended workspace and summarize its result.

#### Terraform state management
- Use the shared Google Cloud Storage backend for Terraform state. The backend bucket is pre-provisioned, and its physical location is fixed; do not recreate it, move it, or make its location environment-specific.
- Configure backend `bucket` and `prefix` in each Terraform root. Use the standardized prefix format `terraform/daedalus/ai-platform/project/<project-slug>/<resource-domain>` with lowercase project and domain slugs (for example, `.../gcp-test-project/networking`). Each root must have its own prefix.
- Keep environment isolation in Terraform workspaces. Do not append a workspace name to the configured prefix; Terraform derives a separate state object for each non-default workspace.
- Treat any backend bucket or prefix change as a state migration. Inspect the existing backend and state destination first, then use `terraform init -migrate-state` when preserving/moving state is intended. Use `-reconfigure` only when deliberately pointing this working directory at an already-correct backend without migrating state. Never casually overwrite or discard remote state.
- Authenticate to GCS through the normal Google credentials chain (such as Application Default Credentials); do not put credentials in backend configuration or commit them.
- Keep the Google provider's bootstrap `project` and `region` fixed in `providers.tf` for this repository (`fade-personal-project` and `asia-southeast2`). Do not derive these provider defaults from the active workspace. Set the target project explicitly on managed resources using the project created/selected for that workspace.
- Before planning, confirm the backend initialized successfully and verify the active workspace. Summarize the plan for that workspace only.
