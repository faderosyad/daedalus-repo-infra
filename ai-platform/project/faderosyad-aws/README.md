# faderosyad-aws

Terraform infrastructure for Fade Rosyad's AWS environment in `ap-southeast-3` (Jakarta) across three isolated workspaces (`dev`, `stg`, `prd`).

The current scope provisions one VPC per environment (`Terraform/networking/`) with DNS support/hostnames enabled, an internet gateway, two public subnets with a public default route, and two private subnets with no NAT gateway or internet egress yet, plus one private S3 bucket per environment (`Terraform/s3/`) with workspace-specific lifecycle and versioning rules.

See [Terraform/README.md](Terraform/README.md) for deployment instructions, state setup, outputs, and tagging details.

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

## Target Cloud Architecture

```mermaid
flowchart TB
    subgraph DEV["Development workspace: dev"]
        DEVVPC["VPC: faderosyad-vpc-dev<br/>10.12.0.0/16"]
        DEVIGW["IGW: faderosyad-igw-dev"]
        DEVRT["Public route table: faderosyad-public-dev<br/>0.0.0.0/0 -> IGW"]
        DEVPUBA["Public 3a: 10.12.1.0/24"]
        DEVPUBB["Public 3b: 10.12.2.0/24"]
        DEVPRIVA["Private 3a: 10.12.3.0/24<br/>no NAT / internet route"]
        DEVPRIVB["Private 3b: 10.12.4.0/24<br/>no NAT / internet route"]
        DEVS3["S3: faderosyad-bucket-openbot-dev<br/>private, AES256, TLS only<br/>expire 3d, versioning Disabled"]
        DEVVPC --> DEVIGW --> DEVRT
        DEVRT --> DEVPUBA
        DEVRT --> DEVPUBB
        DEVVPC --> DEVPRIVA
        DEVVPC --> DEVPRIVB
    end

    subgraph STG["Staging workspace: stg"]
        STGVPC["VPC: faderosyad-vpc-stg<br/>10.13.0.0/16"]
        STGIGW["IGW: faderosyad-igw-stg"]
        STGRT["Public route table: faderosyad-public-stg<br/>0.0.0.0/0 -> IGW"]
        STGPUBA["Public 3a: 10.13.1.0/24"]
        STGPUBB["Public 3b: 10.13.2.0/24"]
        STGPRIVA["Private 3a: 10.13.3.0/24<br/>no NAT / internet route"]
        STGPRIVB["Private 3b: 10.13.4.0/24<br/>no NAT / internet route"]
        STGS3["S3: faderosyad-bucket-openbot-stg<br/>private, AES256, TLS only<br/>expire 7d, versioning Disabled"]
        STGVPC --> STGIGW --> STGRT
        STGRT --> STGPUBA
        STGRT --> STGPUBB
        STGVPC --> STGPRIVA
        STGVPC --> STGPRIVB
    end

    subgraph PRD["Production workspace: prd"]
        PRDVPC["VPC: faderosyad-vpc-prd<br/>10.14.0.0/16"]
        PRDIGW["IGW: faderosyad-igw-prd"]
        PRDRT["Public route table: faderosyad-public-prd<br/>0.0.0.0/0 -> IGW"]
        PRDPUBA["Public 3a: 10.14.1.0/24"]
        PRDPUBB["Public 3b: 10.14.2.0/24"]
        PRDPRIVA["Private 3a: 10.14.3.0/24<br/>no NAT / internet route"]
        PRDPRIVB["Private 3b: 10.14.4.0/24<br/>no NAT / internet route"]
        PRDS3["S3: faderosyad-bucket-openbot-prd<br/>private, AES256, TLS only<br/>no expiry, versioning Enabled"]
        PRDVPC --> PRDIGW --> PRDRT
        PRDRT --> PRDPUBA
        PRDRT --> PRDPUBB
        PRDVPC --> PRDPRIVA
        PRDVPC --> PRDPRIVB
    end
```
