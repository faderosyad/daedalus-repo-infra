# Terraform deployment

The Terraform configuration is split into independent roots by resource domain. Each root has its own GCS backend prefix and workspace state:

- `project/` creates the GCP project and enables the Compute Engine and Cloud Storage APIs.
- `networking/` creates the VPC and subnet for the selected workspace.
- `gcs/` creates three purpose-named Cloud Storage buckets and applies the workspace-specific lifecycle rules.
- `pritunl-vpn/` creates a private Ubuntu 26.04 LTS VM for each workspace, attached to the existing VPC and subnet. It does not create a public IP or firewall rules.
- `haproxy/` creates a private Ubuntu 26.04 LTS HAProxy VM for each workspace, attached to the existing VPC and subnet. It does not create a public IP or firewall rules.

| Purpose | Development | Production | Object lifecycle |
| --- | --- | --- | --- |
| Image | `bucket-image-dev` | `bucket-image-prd` | Dev: delete after 3 days; prd: no lifecycle deletion |
| Data | `bucket-data-dev` | `bucket-data-prd` | Dev: delete after 1 day; prd: no lifecycle deletion |
| Web | `bucket-web-dev` | `bucket-web-prd` | Same lifecycle as the image bucket |

The `dev` and `prd` workspace values are repeated in each root's variables. Keep the project IDs and environment keys aligned across roots. Apply `project/` first, then `networking/`. Apply `pritunl-vpn/` and `haproxy/` after `networking/`, because both look up the existing VPC and subnet. Apply `gcs/` after `project/`; it can otherwise be managed independently.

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

Repeat for `networking/`, `gcs/`, `pritunl-vpn/`, and `haproxy/`, selecting the same environment workspace in each root. Use `prd` for production. Always check the active workspace before planning or applying.
