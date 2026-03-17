# ─── Terraform Configuration ───
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# ─── AWS Provider ───
provider "aws" {
  region                   = var.aws_region
  profile                  = var.aws_profile != "" ? var.aws_profile : null
  shared_config_files      = [pathexpand("~/.aws/config")]
  shared_credentials_files = [pathexpand("~/.aws/credentials")]
  skip_metadata_api_check  = true
}

# ─── VPC ───
resource "aws_vpc" "main" {
    cidr_block = var.vpc_cidr
    enable_dns_support = true
    enable_dns_hostnames = true
    tags = {
        Name = "Lab-VPC"
    }
}

variable "aws_profile" {
  description = "Optional AWS profile name from ~/.aws/config (leave empty to use env credentials)"
  type        = string
  default     = ""
}

locals {
  ec2_key_pair_name = basename(var.key_name)
}

data "aws_key_pair" "selected" {
  key_name = local.ec2_key_pair_name
}

check "key_name_must_not_be_a_local_file_path" {
  assert {
    condition     = var.key_name == local.ec2_key_pair_name
    error_message = "key_name must be an EC2 Key Pair name (e.g., 'aws-key'), not a local file path."
  }
}

check "key_pair_must_exist_in_aws" {
  assert {
    condition     = data.aws_key_pair.selected.key_name != ""
    error_message = "EC2 Key Pair '${local.ec2_key_pair_name}' was not found in this AWS account/region."
  }
}