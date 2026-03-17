# EECE503Q DevOps Labs

Infrastructure-as-Code labs for EECE503Q.

## Repo layout

- `LAB6/` — AWS Terraform lab (VPC, ALB, ASG, security groups, SSM params).

## Quick start (LAB6)

From `LAB6/`:

1. `terraform init`
2. `terraform fmt -recursive`
3. `terraform validate`
4. `terraform plan`
5. `terraform apply`
6. Verify app via ALB DNS output
7. `terraform destroy` when finished

## First-time setup

1. Copy `LAB6/terraform.tfvars.example` to `LAB6/terraform.tfvars`
2. Fill in your own values (`aws_region`, `key_name`, `my_ip`)
3. Ensure your AWS credentials/profile are configured locally

## Git hygiene

- Real state files and local Terraform variable files are ignored.
- Do not commit private keys, local env files, or cloud credentials.
