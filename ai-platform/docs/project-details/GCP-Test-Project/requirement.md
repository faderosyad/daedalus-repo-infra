# GCP Test Project

## Requirements:
Project:
    Development:
        GCP Project id: fade-codex-test-dev
        GCP Project Name: fade-codex-test-dev
    Production:
        GCP Project id: fade-codex-test-prd
        GCP Project Name: fade-codex-test-prd
Enabled API: 
- Compute Engine 
- Storage Bucket
Resources:
    Network:
        VPC: fade-codex-test-[env]
        subnet: ai-subnet[env]
            Development:
                ip-range: 10.10.0.0/24
                region: asia-southeast2
            Production:
                ip-range: 10.11.0.0/24
                region: asia-southeast2
    GCS:
        Development:
            - Name: bucket-1-[env]
              region: asia-southeast2
              lifecyle rule:
                - delete after 3 days
            - Name: bucket-2-[env]
              region: asia-southeast2
              lifecyle rule:
                - delete after 1 days
        Production:
            - Name: bucket-1-[env]
              region: asia-southeast2
              lifecyle rule:
                - no delete
            - Name: bucket-2-[env]
              region: asia-southeast2
              lifecyle rule:
                - no delete

