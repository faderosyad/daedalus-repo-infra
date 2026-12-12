# Terraform deployment

The Terraform configuration is split into independent roots by resource domain. Each root has its own GCS backend prefix and workspace state:

- `project/` creates the GCP project and enables the Compute Engine and Cloud Storage APIs.
- `networking/` creates the VPC and subnet for the selected workspace.
- `gcs/` creates the three Cloud Storage buckets and applies the workspace-specific lifecycle rules.

The `dev` and `prd` workspace values are repeated in each root's variables. Keep the project IDs and environment keys aligned across roots. The project root must be applied before `networking/` or `gcs/`; those roots explicitly target the project ID for the selected workspace. Networking and GCS can then be managed independently.

Initialize and select the same workspace separately in each Terraform root, because each root has its own backend prefix and workspace list:

```sh
cd project/GCP-Test-Project/Terraform/project
terraform init
terraform workspace new dev # first time for this root
# If it already exists, use: terraform workspace select dev
terraform workspace show
terraform plan
terraform apply
```

Repeat for `networking/` and `gcs/`, selecting the same environment workspace. Use `prd` for production. Always check the active workspace before planning or applying.
