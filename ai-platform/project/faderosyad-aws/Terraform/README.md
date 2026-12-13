# Terraform deployment

The `networking/` directory is an independent Terraform root. It creates one VPC per workspace, two public subnets, two private subnets, an internet gateway, and public routing in `ap-southeast-3`.

| Workspace | VPC CIDR | Public subnets (`3a` / `3b`) | Private subnets (`3a` / `3b`) |
| --- | --- | --- | --- |
| `dev` | `10.12.0.0/16` | `10.12.1.0/24` / `10.12.2.0/24` | `10.12.3.0/24` / `10.12.4.0/24` |
| `stg` | `10.13.0.0/16` | `10.13.1.0/24` / `10.13.2.0/24` | `10.13.3.0/24` / `10.13.4.0/24` |
| `prd` | `10.14.0.0/16` | `10.14.1.0/24` / `10.14.2.0/24` | `10.14.3.0/24` / `10.14.4.0/24` |

Each workspace has its own VPC and non-overlapping CIDR range. Private subnets have no default internet route; NAT and private egress were not specified in the architecture context.

## State and workspace setup

Terraform state uses the shared GCS bucket `faderosyad-terraform-state` with the root-specific prefix `terraform/daedalus/ai-platform/project/faderosyad-aws/networking`. Authenticate through the normal Google Cloud credentials chain; do not put credentials in the backend configuration or commit them. Terraform workspaces isolate each environment under this prefix.

Initialize and select a workspace separately in this root. The default workspace is intentionally rejected by the configuration.

```sh
cd project/faderosyad-aws/Terraform/networking
terraform init
terraform workspace new dev # first time; otherwise: terraform workspace select dev
terraform workspace show
terraform plan
terraform apply
```

Repeat with `stg` and `prd` as needed. A workspace's maps select only that environment's subnet CIDRs and names.
