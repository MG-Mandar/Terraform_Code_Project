provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment = var.environment
      ManagedBy   = "Terraform"
      Project     = var.project_name
    }
  }
}

locals {
  name_prefix = "${var.project_name}-${var.environment}"
  bucket_name = lower("${var.project_name}-${var.environment}-${var.bucket_suffix}-${random_id.bucket_suffix.hex}")
}

resource "random_id" "bucket_suffix" {
  byte_length = 4
}

# ── VPC ──────────────────────────────────────────────────────────────
module "vpc" {
  source     = "git::https://github.com/MG-Mandar/VPC-Module.git"
  cidr_block = var.vpc_cidr
  vpc_name   = "${local.name_prefix}-vpc"
}

# ── Subnets (4 subnets via for_each) ─────────────────────────────────
module "subnets" {
  source = "git::https://github.com/MG-Mandar/subnet.git"

  for_each          = var.subnets
  subnet_name       = "${local.name_prefix}-${each.key}"
  cidr_block        = each.value.cidr
  availability_zone = each.value.az
  vpc_id            = module.vpc.vpc_id
  is_public         = each.value.is_public
}

# ── EC2 Instances (2 instances via for_each) ─────────────────────────
module "ec2_instances" {
  source = "git::https://github.com/MG-Mandar/EC2-Module.git"

  for_each      = var.ec2_instances
  instance_name = "${local.name_prefix}-${each.key}"
  ami_id        = each.value.ami_id
  instance_type = each.value.instance_type
  subnet_id     = module.subnets["${each.value.subnet_key}"].subnet_id
  vpc_id        = module.vpc.vpc_id
  environment   = var.environment
}

# ── S3 Bucket ─────────────────────────────────────────────────────────
module "s3_bucket" {
  source      = "git::https://github.com/MG-Mandar/S3bucket.git"
  bucket_name = local.bucket_name
  environment = var.environment
}