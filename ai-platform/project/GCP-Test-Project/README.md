# GCP Test Project

Terraform configuration to create development (`fade-codex-test-dev`) and production (`fade-codex-test-prd`) GCP projects, enable Compute Engine and Cloud Storage APIs, and create a VPC, subnet, and three Cloud Storage buckets in each project.

See [Terraform/README.md](Terraform/README.md) for the domain layout and deployment order.

See the [project architecture context](../../docs/project-architecture/GCP-Test-Project/contexts.md) for the environment and resource baseline.

## Target Cloud Architecture

```mermaid
flowchart TB
    subgraph DEV[Development workspace: dev]
        DEVPROJ[GCP project: fade-codex-test-dev]
        DEVPROJ --> DEVCOMPUTE[Compute Engine API enabled]
        DEVPROJ --> DEVSTORAGE[Cloud Storage API enabled]
        DEVCOMPUTE --> DEVVPC[VPC: fade-codex-test-dev]
        DEVVPC --> DEVSUBNET[Subnet: ai-subnetdev<br/>10.10.0.0/24<br/>asia-southeast2]
        DEVSTORAGE --> DEVB1[Bucket: bucket-1-dev<br/>delete objects after 3 days]
        DEVSTORAGE --> DEVB2[Bucket: bucket-2-dev<br/>delete objects after 1 day]
        DEVSTORAGE --> DEVB3[Bucket: bucket-3-dev<br/>delete objects after 3 days]
    end

    subgraph PRD[Production workspace: prd]
        PRDPROJ[GCP project: fade-codex-test-prd]
        PRDPROJ --> PRDCOMPUTE[Compute Engine API enabled]
        PRDPROJ --> PRDSTORAGE[Cloud Storage API enabled]
        PRDCOMPUTE --> PRDVPC[VPC: fade-codex-test-prd]
        PRDVPC --> PRDSUBNET[Subnet: ai-subnetprd<br/>10.11.0.0/24<br/>asia-southeast2]
        PRDSTORAGE --> PRDB1[Bucket: bucket-1-prd<br/>no lifecycle deletion]
        PRDSTORAGE --> PRDB2[Bucket: bucket-2-prd<br/>no lifecycle deletion]
        PRDSTORAGE --> PRDB3[Bucket: bucket-3-prd<br/>no lifecycle deletion]
    end
```
