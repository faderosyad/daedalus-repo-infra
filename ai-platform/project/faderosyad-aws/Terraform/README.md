# Terraform deployment

Each directory under `Terraform/` is an independent Terraform root with its own GCS backend prefix and workspace state.

## `networking/`

Creates one VPC per workspace, two public subnets, two private subnets, an internet gateway, and public routing in `ap-southeast-3`.

| Workspace | VPC CIDR | Public subnets (`3a` / `3b`) | Private subnets (`3a` / `3b`) |
| --- | --- | --- | --- |
| `dev` | `10.12.0.0/16` | `10.12.1.0/24` / `10.12.2.0/24` | `10.12.3.0/24` / `10.12.4.0/24` |
| `stg` | `10.13.0.0/16` | `10.13.1.0/24` / `10.13.2.0/24` | `10.13.3.0/24` / `10.13.4.0/24` |
| `prd` | `10.14.0.0/16` | `10.14.1.0/24` / `10.14.2.0/24` | `10.14.3.0/24` / `10.14.4.0/24` |

Each workspace has its own VPC and non-overlapping CIDR range. Private subnets have no default internet route; NAT and private egress were not specified in the architecture context.

## `s3/`

Creates one private S3 bucket per workspace in `ap-southeast-3` with `force_destroy = false`, all public access blocked, `BucketOwnerEnforced` ownership (ACLs disabled), `SSE-S3` (`AES256`) default encryption, and a bucket policy denying non-HTTPS requests (`aws:SecureTransport = false`).

| Workspace | Bucket name | Versioning | Object expiration | Abort incomplete multipart uploads |
| --- | --- | --- | --- | --- |
| `dev` | `faderosyad-bucket-openbot-dev` | `Disabled` | `3` days | `7` days |
| `stg` | `faderosyad-bucket-openbot-stg` | `Disabled` | `7` days | `7` days |
| `prd` | `faderosyad-bucket-openbot-prd` | `Enabled` | None | `7` days |

Outputs: `workspace`, `bucket_name`, `bucket_arn`, and `bucket_regional_domain_name`.

> **Private subnet note:** Private subnets in `networking/` do not have a NAT gateway yet. Workloads running in private subnets will need an S3 Gateway VPC Endpoint later to reach these buckets privately.

## State and workspace setup

Terraform state uses the shared GCS bucket `faderosyad-terraform-state` with a root-specific prefix:

| Root | Backend prefix |
| --- | --- |
| `networking/` | `terraform/daedalus/ai-platform/project/faderosyad-aws/networking` |
| `s3/` | `terraform/daedalus/ai-platform/project/faderosyad-aws/s3` |

Authenticate through the normal Google Cloud credentials chain; do not put credentials in the backend configuration or commit them. Terraform workspaces (`dev`, `stg`, `prd`) isolate each environment under each prefix. The `default` workspace is not a valid environment (`s3/` explicitly rejects it with a precondition).

### Deploy `networking/`

```sh
cd project/faderosyad-aws/Terraform/networking
terraform init
terraform workspace new dev # first time; otherwise: terraform workspace select dev
terraform workspace show
terraform plan
terraform apply
```

### Deploy `s3/`

```sh
cd project/faderosyad-aws/Terraform/s3
terraform init
terraform workspace new dev # first time; otherwise: terraform workspace select dev
terraform workspace show
terraform plan
terraform apply
```

Repeat with `stg` and `prd` as needed. A workspace's maps select only that environment's resource names and settings.
