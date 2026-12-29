terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "4.0.6"
    }
    time = {
      source  = "hashicorp/time"
      version = "0.14.2"
    }
  }

  backend "gcs" {
    bucket = "faderosyad-terraform-state"
    prefix = "terraform/daedalus/ai-platform/project/faderosyad-aws/eks"
  }
}
