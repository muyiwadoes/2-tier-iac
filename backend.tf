terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0.0"
    }
  }

  backend "s3" {
    # Replace with the bucket name created by the bootstrap-s3 configuration.
    bucket       = "REPLACE_WITH_2_TIER_IAC_BUCKET_NAME"
    key          = "terraform-state/2-tier-iac.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
