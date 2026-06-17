terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    # filled in via -backend-config so the same code works across envs.
    # see backend.hcl.example
    key = "prod/terraform.tfstate"
  }
}

provider "aws" {
  region = var.region
  default_tags {
    tags = local.tags
  }
}

locals {
  project     = "dataplatform"
  environment = "prod"
  tags = {
    project     = local.project
    environment = local.environment
    managed_by  = "terraform"
    owner       = "data-eng"
  }
}

module "data_lake" {
  source      = "../../modules/data_lake"
  project     = local.project
  environment = local.environment
  tags        = local.tags
}

module "iam" {
  source      = "../../modules/iam"
  project     = local.project
  environment = local.environment
  bucket_arns = values(module.data_lake.bucket_arns)
  tags        = local.tags
}

module "glue" {
  source         = "../../modules/glue"
  project        = local.project
  environment    = local.environment
  raw_bucket     = module.data_lake.raw_bucket
  scripts_bucket = module.data_lake.bucket_names["curated"]
  glue_role_arn  = module.iam.glue_role_arn
}

module "warehouse" {
  source             = "../../modules/warehouse"
  project            = local.project
  environment        = local.environment
  admin_password     = var.redshift_admin_password
  namespace_role_arn = module.iam.glue_role_arn
  tags               = local.tags
}
