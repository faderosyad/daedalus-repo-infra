provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project     = "faderosyad-aws"
      Environment = terraform.workspace
      ManagedBy   = "Terraform"
    }
  }
}

provider "tls" {}

provider "time" {}
