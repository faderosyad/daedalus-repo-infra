# faderosyad-aws

Terraform infrastructure for Fade Rosyad's AWS environment in `ap-southeast-3` (Jakarta) across three isolated workspaces (`dev`, `stg`, `prd`).

The current scope provisions one VPC per environment (`Terraform/networking/`) with DNS support/hostnames enabled, an internet gateway, two public subnets with a public default route, a single NAT gateway with a private route table for private subnet internet egress, one Amazon EKS cluster with private managed worker nodes (`Terraform/eks/`), and two private S3 buckets per environment (`Terraform/s3/`): `faderosyad-bucket-openbot-[env]` (stacked resources with workspace-specific lifecycle and versioning rules) and `faderosyad-ai-bucket-[env]` (pinned public module with no retention or lifecycle policies and `force_destroy = true`).

See [Terraform/README.md](Terraform/README.md) for deployment instructions, apply order, state setup, outputs, and tagging details.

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
- **NAT Gateway**: `faderosyad-nat-[env]` with Elastic IP `faderosyad-nat-eip-[env]` in public subnet `ap-southeast-3a` (one per workspace)
- **Subnet tiering**: Public and private `/24` subnets per AZ (4 subnets per environment)
- **Public subnet name pattern**: `faderosyad-public-[az]-[env]` (`Tier = public`, auto-assign public IP enabled, tagged `kubernetes.io/role/elb = 1` and `kubernetes.io/cluster/faderosyad-eks-[env] = shared`)
- **Private subnet name pattern**: `faderosyad-private-[az]-[env]` (`Tier = private`, auto-assign public IP disabled, tagged `kubernetes.io/role/internal-elb = 1` and `kubernetes.io/cluster/faderosyad-eks-[env] = shared`)
- **Public route table**: `faderosyad-public-[env]` routes `0.0.0.0/0` to `faderosyad-igw-[env]`, associated with both public subnets
- **Private route table**: `faderosyad-private-[env]` routes `0.0.0.0/0` to `faderosyad-nat-[env]`, associated with both private subnets
- **CIDR continuity**: Continues from `GCP-Test-Project` (`10.10.0.0/24`, `10.11.0.0/24`)

| Workspace | VPC CIDR | Public Subnets (`ap-southeast-3a` / `ap-southeast-3b`) | Private Subnets (`ap-southeast-3a` / `ap-southeast-3b`) |
| --- | --- | --- | --- |
| `dev` | `10.12.0.0/16` | `10.12.1.0/24` / `10.12.2.0/24` | `10.12.3.0/24` / `10.12.4.0/24` |
| `stg` | `10.13.0.0/16` | `10.13.1.0/24` / `10.13.2.0/24` | `10.13.3.0/24` / `10.13.4.0/24` |
| `prd` | `10.14.0.0/16` | `10.14.1.0/24` / `10.14.2.0/24` | `10.14.3.0/24` / `10.14.4.0/24` |

### EKS

- **Cluster name pattern**: `faderosyad-eks-[env]` (`Terraform/eks/`, apply after `Terraform/networking/`)
- **Kubernetes version**: `1.37` (`STANDARD` upgrade support policy)
- **Authentication & API endpoint**: `API_AND_CONFIG_MAP` with creator admin bootstrap enabled; private endpoint enabled in all workspaces, public endpoint enabled in `dev`/`stg` and disabled (`false`) by default in `prd`
- **Control plane logging**: `api`, `audit`, and `authenticator` logs sent to `/aws/eks/faderosyad-eks-[env]/cluster` (retention: `7` days `dev`, `14` days `stg`, `30` days `prd`)
- **Managed node group**: `faderosyad-eks-ng-[env]` running `AL2023_x86_64_STANDARD` in private subnets (`ap-southeast-3a`, `ap-southeast-3b`)
- **Managed addons**: `vpc-cni`, `kube-proxy`, `eks-pod-identity-agent`, `coredns`, and `aws-ebs-csi-driver`
- **Workload IAM**: EKS Pod Identity association for `aws-ebs-csi-driver` (`kube-system/ebs-csi-controller-sa`, trust policy scoped with `aws:SourceAccount` and `aws:SourceArn`), plus OIDC provider for IRSA compatibility

| Workspace | Cluster Name | API Public Endpoint | Node Instance Types | Capacity Type | Min / Desired / Max | Disk (GiB) | Log Retention |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `dev` | `faderosyad-eks-dev` | Enabled | `t3.medium` | `SPOT` | `1 / 2 / 3` | 20 | 7 days |
| `stg` | `faderosyad-eks-stg` | Enabled | `t3.medium` | `SPOT` | `2 / 2 / 4` | 30 | 14 days |
| `prd` | `faderosyad-eks-prd` | Disabled (private only) | `t3.large` | `ON_DEMAND` | `2 / 3 / 6` | 50 | 30 days |

### S3

All buckets are in `ap-southeast-3`, managed under `Terraform/s3/`, and share the private security baseline (all S3 Block Public Access settings enabled, `BucketOwnerEnforced` ownership with ACLs disabled, `SSE-S3` `AES256` encryption, and HTTPS-only bucket policy denying `aws:SecureTransport = false`).

#### `faderosyad-bucket-openbot-[env]` (stacked resources, unchanged)

- **Protection**: `force_destroy = false`

| Workspace | Bucket name | Object expiration | Incomplete multipart upload abort | Versioning |
| --- | --- | --- | --- | --- |
| `dev` | `faderosyad-bucket-openbot-dev` | 3 days | 7 days | Disabled |
| `stg` | `faderosyad-bucket-openbot-stg` | 7 days | 7 days | Disabled |
| `prd` | `faderosyad-bucket-openbot-prd` | None | 7 days | Enabled |

#### `faderosyad-ai-bucket-[env]` (`terraform-aws-modules/s3-bucket/aws` `5.18.0`)

- **Retention / Object Lock**: None (`object_lock_enabled = false`, versioning disabled)
- **Deletion / Lifecycle policy**: None (`lifecycle_rule = []`)
- **Protection**: `force_destroy = true` in all workspaces (explicit owner override of the default `false` guideline; allows deleting non-empty buckets)

| Workspace | Bucket name | Retention / Versioning | Lifecycle / Deletion policy | `force_destroy` |
| --- | --- | --- | --- | --- |
| `dev` | `faderosyad-ai-bucket-dev` | None / Disabled | None | `true` |
| `stg` | `faderosyad-ai-bucket-stg` | None / Disabled | None | `true` |
| `prd` | `faderosyad-ai-bucket-prd` | None / Disabled | None | `true` |

## Target Cloud Architecture

```mermaid
flowchart TB
    subgraph DEV["Development workspace: dev"]
        DEVVPC["VPC: faderosyad-vpc-dev<br/>10.12.0.0/16"]
        DEVIGW["IGW: faderosyad-igw-dev"]
        DEVRT["Public RT: faderosyad-public-dev<br/>0.0.0.0/0 -> IGW"]
        DEVPUBA["Public 3a: 10.12.1.0/24<br/>NAT GW: faderosyad-nat-dev"]
        DEVPUBB["Public 3b: 10.12.2.0/24"]
        DEVPRT["Private RT: faderosyad-private-dev<br/>0.0.0.0/0 -> NAT GW"]
        DEVPRIVA["Private 3a: 10.12.3.0/24"]
        DEVPRIVB["Private 3b: 10.12.4.0/24"]
        DEVEKS["EKS: faderosyad-eks-dev (1.37)<br/>SPOT t3.medium (1-3) + 5 addons"]
        DEVS3["S3: faderosyad-bucket-openbot-dev<br/>private, AES256, TLS only, expire 3d"]
        DEVAIS3["S3: faderosyad-ai-bucket-dev<br/>module 5.18.0, private, AES256, TLS only<br/>no retention/lifecycle, force_destroy=true"]
        DEVVPC --> DEVIGW --> DEVRT
        DEVRT --> DEVPUBA
        DEVRT --> DEVPUBB
        DEVPUBA --> DEVPRT
        DEVPRT --> DEVPRIVA
        DEVPRT --> DEVPRIVB
        DEVPRIVA --> DEVEKS
        DEVPRIVB --> DEVEKS
    end

    subgraph STG["Staging workspace: stg"]
        STGVPC["VPC: faderosyad-vpc-stg<br/>10.13.0.0/16"]
        STGIGW["IGW: faderosyad-igw-stg"]
        STGRT["Public RT: faderosyad-public-stg<br/>0.0.0.0/0 -> IGW"]
        STGPUBA["Public 3a: 10.13.1.0/24<br/>NAT GW: faderosyad-nat-stg"]
        STGPUBB["Public 3b: 10.13.2.0/24"]
        STGPRT["Private RT: faderosyad-private-stg<br/>0.0.0.0/0 -> NAT GW"]
        STGPRIVA["Private 3a: 10.13.3.0/24"]
        STGPRIVB["Private 3b: 10.13.4.0/24"]
        STGEKS["EKS: faderosyad-eks-stg (1.37)<br/>SPOT t3.medium (2-4) + 5 addons"]
        STGS3["S3: faderosyad-bucket-openbot-stg<br/>private, AES256, TLS only, expire 7d"]
        STGAIS3["S3: faderosyad-ai-bucket-stg<br/>module 5.18.0, private, AES256, TLS only<br/>no retention/lifecycle, force_destroy=true"]
        STGVPC --> STGIGW --> STGRT
        STGRT --> STGPUBA
        STGRT --> STGPUBB
        STGPUBA --> STGPRT
        STGPRT --> STGPRIVA
        STGPRT --> STGPRIVB
        STGPRIVA --> STGEKS
        STGPRIVB --> STGEKS
    end

    subgraph PRD["Production workspace: prd"]
        PRDVPC["VPC: faderosyad-vpc-prd<br/>10.14.0.0/16"]
        PRDIGW["IGW: faderosyad-igw-prd"]
        PRDRT["Public RT: faderosyad-public-prd<br/>0.0.0.0/0 -> IGW"]
        PRDPUBA["Public 3a: 10.14.1.0/24<br/>NAT GW: faderosyad-nat-prd"]
        PRDPUBB["Public 3b: 10.14.2.0/24"]
        PRDPRT["Private RT: faderosyad-private-prd<br/>0.0.0.0/0 -> NAT GW"]
        PRDPRIVA["Private 3a: 10.14.3.0/24"]
        PRDPRIVB["Private 3b: 10.14.4.0/24"]
        PRDEKS["EKS: faderosyad-eks-prd (1.37)<br/>ON_DEMAND t3.large (2-6), private API"]
        PRDS3["S3: faderosyad-bucket-openbot-prd<br/>private, AES256, TLS only, versioned"]
        PRDAIS3["S3: faderosyad-ai-bucket-prd<br/>module 5.18.0, private, AES256, TLS only<br/>no retention/lifecycle, force_destroy=true"]
        PRDVPC --> PRDIGW --> PRDRT
        PRDRT --> PRDPUBA
        PRDRT --> PRDPUBB
        PRDPUBA --> PRDPRT
        PRDPRT --> PRDPRIVA
        PRDPRT --> PRDPRIVB
        PRDPRIVA --> PRDEKS
        PRDPRIVB --> PRDEKS
    end
```
