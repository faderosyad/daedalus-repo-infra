# faderosyad-aws

Terraform infrastructure for Fade Rosyad's AWS environment in the Jakarta region (`ap-southeast-3`).

The current scope creates isolated workspace-specific VPCs with public and private subnets (`Terraform/networking/`) and private S3 buckets with workspace-based lifecycle and versioning rules (`Terraform/s3/`). See [Terraform/README.md](Terraform/README.md) for setup and deployment instructions, and the [architecture context](../../docs/project-architecture/faderosyad-aws/contexts.md) for the source requirements.
