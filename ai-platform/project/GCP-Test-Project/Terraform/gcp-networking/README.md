# GCP Networking

This Terraform stack creates the project and networking resources for the currently selected Terraform workspace, as specified in `docs/GCP-Test-Project/requirement.md`:

| Workspace | Project ID and name | VPC | Subnet | CIDR | Region |
| --- | --- | --- | --- | --- | --- |
| `dev` | `ai-test-dev` | `ai-test-dev` | `ai-subnetdev` | `10.10.0.0/24` | `asia-southeast2` |
| `prd` | `ai-test-prd` | `ai-test-prd` | `ai-subnetprd` | `10.11.0.0/24` | `asia-southeast2` |

Each workspace creates only its own project, enables `compute.googleapis.com` there, and creates that project's VPC and subnet. The requirements do not currently define staging resources.

Run Terraform from this directory. Authenticate with Google Cloud Application Default Credentials or configure the provider credentials through the standard Google provider environment variables.

```sh
terraform init
terraform workspace new dev # first time only; use `terraform workspace select dev` if it already exists
terraform workspace show
terraform workspace select dev # to select the workspace that will be working on. if not run, the workspace would be default and plan failed
terraform plan
terraform apply
```

Select `prd` instead of `dev` when targeting production. Always check the active workspace before planning or applying. Set `org_id` or `folder_id` if the projects must be created under a specific organization or folder; omit both to use the caller's default project placement.
