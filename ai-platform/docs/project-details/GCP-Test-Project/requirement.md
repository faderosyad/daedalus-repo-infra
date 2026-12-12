# GCP Test Project

## Requirements:
Project:
    Development:
        GCP Project id: ai-test-dev
        GCP Project Name: ai-test-dev
    Production:
        GCP Project id: ai-test-prd
        GCP Project Name: ai-test-prd
Enabled API: Compute Engine 
Resources:
    Network:
        VPC: ai-test-[env]
        subnet: ai-subnet[env]
            Development:
                ip-range: 10.10.0.0/24
                region: asia-southeast2
            Development:
                ip-range: 10.11.0.0/24
                region: asia-southeast2

