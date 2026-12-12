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

### GCS

All buckets are in `asia-southeast2`.

| Workspace | Bucket name | Object lifecycle |
| --- | --- | --- |
| `dev` | `bucket-1-dev` | Delete objects after 3 days |
| `dev` | `bucket-2-dev` | Delete objects after 1 day |
| `dev` | `bucket-3-dev` | Delete objects after 3 days (same as bucket 1) |
| `prd` | `bucket-1-prd` | No lifecycle deletion |
| `prd` | `bucket-2-prd` | No lifecycle deletion |
| `prd` | `bucket-3-prd` | No lifecycle deletion (same as bucket 1) |
