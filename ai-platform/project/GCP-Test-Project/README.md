# GCP Test Project

Terraform configuration to create development (`fade-codex-test-dev`) and production (`fade-codex-test-prd`) GCP projects, enable Compute Engine and Cloud Storage APIs, create a VPC, subnet, and three Cloud Storage buckets in each project, and add private Pritunl VPN and HAProxy VMs per environment.

See [Terraform/README.md](Terraform/README.md) for the domain layout, backend prefixes, workspace commands, and deployment order.

## Architecture Baseline

- **Cloud Provider**: GCP
- **Region**: `asia-southeast2` (Jakarta)
- **Tooling**: Terraform (state stored in shared GCS bucket `faderosyad-terraform-state`)

Environment tokens used in resource names:

| Environment | Workspace | `[env]` value |
| --- | --- | --- |
| Development | `dev` | `dev` |
| Production | `prd` | `prd` |

## Resources

### GCP Project

| Workspace | Project ID | Project name |
| --- | --- | --- |
| `dev` | `fade-codex-test-dev` | `fade-codex-test-dev` |
| `prd` | `fade-codex-test-prd` | `fade-codex-test-prd` |

Enabled APIs in each project:

- Compute Engine (`compute.googleapis.com`)
- Cloud Storage (`storage.googleapis.com`)

### Networking

- VPC name pattern: `fade-codex-test-[env]`
- Subnet name pattern: `ai-subnet[env]`

| Workspace | Subnet CIDR | Region |
| --- | --- | --- |
| `dev` | `10.10.0.0/24` | `asia-southeast2` |
| `prd` | `10.11.0.0/24` | `asia-southeast2` |

### Pritunl VPN VM

| Workspace | VM name | Machine type | OS | Boot disk | Zone | Network |
| --- | --- | --- | --- | --- | --- | --- |
| `dev` | `pritunl-vpn-dev` | `e2-small` | Ubuntu 26.04 LTS | 50 GB | `asia-southeast2-a` | Existing `fade-codex-test-dev` VPC and `ai-subnetdev` subnet |
| `prd` | `pritunl-vpn-prd` | `e2-small` | Ubuntu 26.04 LTS | 50 GB | `asia-southeast2-a` | Existing `fade-codex-test-prd` VPC and `ai-subnetprd` subnet |

Both instances have no external IP and no firewall rules in this phase. GCP-level IP forwarding is enabled for the VPN role; guest OS forwarding and Pritunl setup are deferred to Ansible.

### HAProxy VM

| Workspace | VM name | Machine type | OS | Boot disk | Zone | Network |
| --- | --- | --- | --- | --- | --- | --- |
| `dev` | `haproxy-dev` | `e2-small` | Ubuntu 26.04 LTS | 50 GB | `asia-southeast2-a` | Existing `fade-codex-test-dev` VPC and `ai-subnetdev` subnet |
| `prd` | `haproxy-prd` | `e2-small` | Ubuntu 26.04 LTS | 50 GB | `asia-southeast2-a` | Existing `fade-codex-test-prd` VPC and `ai-subnetprd` subnet |

Both instances have no external IP and no firewall rules in this phase. HAProxy software installation and proxy configuration are deferred to Ansible.

### GCS

All buckets are in `asia-southeast2`.

| Workspace | Bucket name | Object lifecycle |
| --- | --- | --- |
| `dev` | `bucket-image-dev` | Delete objects after 3 days |
| `dev` | `bucket-data-dev` | Delete objects after 1 day |
| `dev` | `bucket-web-dev` | Delete objects after 3 days (same as image bucket) |
| `prd` | `bucket-image-prd` | No lifecycle deletion |
| `prd` | `bucket-data-prd` | No lifecycle deletion |
| `prd` | `bucket-web-prd` | No lifecycle deletion (same as image bucket) |

## Target Cloud Architecture

```mermaid
flowchart TB
    subgraph DEV[Development workspace: dev]
        DEVPROJ[GCP project: fade-codex-test-dev]
        DEVPROJ --> DEVCOMPUTE[Compute Engine API enabled]
        DEVPROJ --> DEVSTORAGE[Cloud Storage API enabled]
        DEVPROJ --> DEVVM[Pritunl VM: pritunl-vpn-dev<br/>e2-small · Ubuntu 26.04<br/>no external IP]
        DEVPROJ --> DEVHAPROXY[HAProxy VM: haproxy-dev<br/>e2-small · Ubuntu 26.04<br/>no external IP]
        DEVCOMPUTE --> DEVVPC[VPC: fade-codex-test-dev]
        DEVVPC --> DEVSUBNET[Subnet: ai-subnetdev<br/>10.10.0.0/24<br/>asia-southeast2]
        DEVSUBNET --> DEVVM
        DEVSUBNET --> DEVHAPROXY
        DEVSTORAGE --> DEVB1[Image bucket: bucket-image-dev<br/>delete objects after 3 days]
        DEVSTORAGE --> DEVB2[Data bucket: bucket-data-dev<br/>delete objects after 1 day]
        DEVSTORAGE --> DEVB3[Web bucket: bucket-web-dev<br/>delete objects after 3 days]
    end

    subgraph PRD[Production workspace: prd]
        PRDPROJ[GCP project: fade-codex-test-prd]
        PRDPROJ --> PRDCOMPUTE[Compute Engine API enabled]
        PRDPROJ --> PRDSTORAGE[Cloud Storage API enabled]
        PRDPROJ --> PRDVM[Pritunl VM: pritunl-vpn-prd<br/>e2-small · Ubuntu 26.04<br/>no external IP]
        PRDPROJ --> PRDHAPROXY[HAProxy VM: haproxy-prd<br/>e2-small · Ubuntu 26.04<br/>no external IP]
        PRDCOMPUTE --> PRDVPC[VPC: fade-codex-test-prd]
        PRDVPC --> PRDSUBNET[Subnet: ai-subnetprd<br/>10.11.0.0/24<br/>asia-southeast2]
        PRDSUBNET --> PRDVM
        PRDSUBNET --> PRDHAPROXY
        PRDSTORAGE --> PRDB1[Image bucket: bucket-image-prd<br/>no lifecycle deletion]
        PRDSTORAGE --> PRDB2[Data bucket: bucket-data-prd<br/>no lifecycle deletion]
        PRDSTORAGE --> PRDB3[Web bucket: bucket-web-prd<br/>no lifecycle deletion]
    end
```
