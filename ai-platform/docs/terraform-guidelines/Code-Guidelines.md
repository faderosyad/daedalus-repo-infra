# Terraform Guidelines

## Terraform Convention
- Always use public provider as possible
- Always pin down the version of the resources that will be use
- After finish the terraform file, always run `terraform fmt` to tidy up its formatting
- Isolate each environment with a Terraform workspace. A plan or apply in one workspace must target only that workspace's environment.
- Before planning, inspect the active workspace with `terraform workspace show`; select the intended `dev`, `stg`, or `prd` workspace first. Do not assume the default workspace is an environment.
- For values that differ by environment, use typed Terraform variables keyed by workspace name (for example `project_id[terraform.workspace]`, `project_name[terraform.workspace]`, and `subnet_cidr[terraform.workspace]`). Keep shared values such as region in ordinary single-value variables.
- Keep environment keys consistent across related variable maps and the workspaces. Add values only for environments included in that project's requirements; do not invent staging resources just because `stg` is a standard environment name.
- Document workspace selection and the active-workspace effect in the Terraform README. Run the plan only after selecting the intended workspace and summarize its result.

#### Terraform state management
- Use the shared Google Cloud Storage backend for Terraform state. The backend bucket is pre-provisioned, and its physical location is fixed; do not recreate it, move it, or make its location environment-specific.
- Configure backend `bucket` and `prefix` in each Terraform root. Use the standardized prefix format `terraform/daedalus/ai-platform/project/<project-slug>/<resource-group>` with lowercase project and resource-group slugs (for example, `.../gcp-test-project/gcp-networking`).
- Keep environment isolation in Terraform workspaces. Do not append a workspace name to the configured prefix; Terraform derives a separate state object for each non-default workspace.
- Treat any backend bucket or prefix change as a state migration. Inspect the existing backend and state destination first, then use `terraform init -migrate-state` when preserving/moving state is intended. Use `-reconfigure` only when deliberately pointing this working directory at an already-correct backend without migrating state. Never casually overwrite or discard remote state.
- Authenticate to GCS through the normal Google credentials chain (such as Application Default Credentials); do not put credentials in backend configuration or commit them.
- Keep the Google provider's bootstrap `project` and `region` fixed in `providers.tf` for this repository (`fade-personal-project` and `asia-southeast2`). Do not derive these provider defaults from the active workspace. Set the target project explicitly on managed resources using the project created/selected for that workspace.
- Before planning, confirm the backend initialized successfully and verify the active workspace. Summarize the plan for that workspace only.