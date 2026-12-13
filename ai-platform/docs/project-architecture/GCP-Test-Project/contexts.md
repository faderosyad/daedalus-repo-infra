# GCP Test Project

## Architecture Baseline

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
