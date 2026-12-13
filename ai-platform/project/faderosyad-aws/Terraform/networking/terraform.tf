terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "gcs" {
    bucket = "faderosyad-terraform-state"
    prefix = "terraform/daedalus/ai-platform/project/faderosyad-aws/networking"
  }
}
