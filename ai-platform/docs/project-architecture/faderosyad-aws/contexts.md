# faderosyad-aws

## Architecture Baseline

- **Cloud Provider**: AWS
- **Region**: `ap-southeast-3` (Jakarta)
- **Tooling**: Terraform (state stored in shared GCS bucket `faderosyad-terraform-state`)
- **Default Tags**: `Project = faderosyad-aws`, `Environment = [env]`, `ManagedBy = Terraform`

Environment tokens used in resource names:

| Environment | Workspace | `[env]` value |
| --- | --- | --- |
| Development | `dev` | `dev` |
| Staging | `stg` | `stg` |
| Production | `prd` | `prd` |

## Resources

### Networking

- **VPC name pattern**: `faderosyad-vpc-[env]` (DNS support and DNS hostnames enabled)
- **VPC CIDR**: `10.12.0.0/16` (`dev`), `10.13.0.0/16` (`stg`), `10.14.0.0/16` (`prd`)
- **Availability Zones**: 2 zones (`ap-southeast-3a`, `ap-southeast-3b`)
- **Internet Gateway name pattern**: `faderosyad-igw-[env]` (one per VPC)
- **Subnet tiering**: Public and private `/24` subnets per AZ (4 subnets per environment)
- **Public subnet name pattern**: `faderosyad-public-[az]-[env]` (`Tier = public`, auto-assign public IP enabled)
- **Private subnet name pattern**: `faderosyad-private-[az]-[env]` (`Tier = private`, auto-assign public IP disabled)
- **Public route table**: `faderosyad-public-[env]` routes `0.0.0.0/0` to `faderosyad-igw-[env]`, associated with both public subnets
- **Private routing**: No explicit private route table, NAT gateway, VPC endpoints, or default internet route in this baseline (falls back to the VPC main route table, local traffic only)
- **CIDR continuity**: Continues from `GCP-Test-Project` (`10.10.0.0/24`, `10.11.0.0/24`)

| Workspace | VPC CIDR | Public Subnets (`ap-southeast-3a` / `ap-southeast-3b`) | Private Subnets (`ap-southeast-3a` / `ap-southeast-3b`) |
| --- | --- | --- | --- |
| `dev` | `10.12.0.0/16` | `10.12.1.0/24` / `10.12.2.0/24` | `10.12.3.0/24` / `10.12.4.0/24` |
| `stg` | `10.13.0.0/16` | `10.13.1.0/24` / `10.13.2.0/24` | `10.13.3.0/24` / `10.13.4.0/24` |
| `prd` | `10.14.0.0/16` | `10.14.1.0/24` / `10.14.2.0/24` | `10.14.3.0/24` / `10.14.4.0/24` |

### S3

All buckets are in `ap-southeast-3` and use the exact environment-specific names below.

- **Bucket name pattern**: `faderosyad-bucket-openbot-[env]`
- **Shared security defaults**: all S3 Block Public Access settings enabled, `BucketOwnerEnforced` ownership (ACLs disabled), `SSE-S3` encryption (`AES256`), bucket policy denying non-HTTPS requests (`aws:SecureTransport = false`), and `force_destroy = false`

| Workspace | Bucket name | Object expiration | Incomplete multipart upload abort | Versioning |
| --- | --- | --- | --- | --- |
| `dev` | `faderosyad-bucket-openbot-dev` | 3 days | 7 days | Disabled |
| `stg` | `faderosyad-bucket-openbot-stg` | 7 days | 7 days | Disabled |
| `prd` | `faderosyad-bucket-openbot-prd` | None | 7 days | Enabled |
