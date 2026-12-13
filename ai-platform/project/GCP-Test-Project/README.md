# GCP Test Project

Terraform configuration to create development (`fade-codex-test-dev`) and production (`fade-codex-test-prd`) GCP projects, enable Compute Engine and Cloud Storage APIs, create a VPC, subnet, and three Cloud Storage buckets in each project, and add private Pritunl VPN and HAProxy VMs per environment.

See [Terraform/README.md](Terraform/README.md) for the domain layout and deployment order.

See the [project architecture context](../../docs/project-architecture/GCP-Test-Project/contexts.md) for the environment and resource baseline.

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
