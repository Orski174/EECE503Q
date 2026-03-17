# Copilot Instructions for EECE503Q / LAB6

## Scope and intent
- This repo is an AWS Terraform lab submission. Core IaC code lives in [LAB6](../LAB6).
- Optimize for clarity and reproducible lab outcomes, not production-hardening.

## Big-picture architecture (read across files)
- Entrypoint is [LAB6/main.tf](../LAB6/main.tf): provider config, VPC creation, AWS key pair validation checks.
- Network topology is split in [LAB6/network.tf](../LAB6/network.tf):
	- 1 VPC, 2 public subnets (different AZs), 1 private subnet.
	- IGW + NAT GW, with separate public/private route tables.
- Security boundaries are in [LAB6/security.tf](../LAB6/security.tf):
	- `bastion` SG: SSH from `var.my_ip`.
	- `alb` SG: HTTP from internet.
	- `web` SG: HTTP only from ALB SG, SSH only from bastion SG.
- Compute + scaling path:
	- [LAB6/compute.tf](../LAB6/compute.tf) creates a bastion and a standalone `aws_instance.web` (initial test instance).
	- [LAB6/asg.tf](../LAB6/asg.tf) defines launch template + ASG (1-4 instances, desired 2) and target tracking CPU policy.
	- [LAB6/alb.tf](../LAB6/alb.tf) defines ALB, target group, listener, and also attaches standalone `aws_instance.web` to the target group.
- Bootstrapping script [LAB6/userdata/web.sh](../LAB6/userdata/web.sh) installs Apache and writes instance metadata (instance ID, AZ) to `index.html` for load-balancing verification.
- Secrets/parameter integration is in [LAB6/secrets.tf](../LAB6/secrets.tf): SSM parameters + EC2 IAM role/profile with `ssm:GetParameter*` on `/lab/*`.

## Project-specific workflows
- Run all Terraform commands from [LAB6](../LAB6).
- Typical sequence used by this repo:
	1. `terraform init`
	2. `terraform fmt -recursive`
	3. `terraform validate`
	4. `terraform plan`
	5. `terraform apply`
	6. Verify via ALB DNS output and instance ID rotation on refresh.
	7. `terraform destroy` when done.
- Evidence/report workflow is documented in [LAB6/report.md](../LAB6/report.md).

## Conventions to preserve
- Keep resources modularized by concern (`network.tf`, `security.tf`, `compute.tf`, `asg.tf`, `alb.tf`, `secrets.tf`).
- Keep `Name` tags and `Lab-*` naming pattern consistent.
- Preserve variable-driven configuration in [LAB6/variables.tf](../LAB6/variables.tf) and environment values in [LAB6/terraform.tfvars](../LAB6/terraform.tfvars).
- Do not replace `var.key_name` semantics: this project expects an EC2 key pair name (enforced by checks in [LAB6/main.tf](../LAB6/main.tf)).
- If changing user data, keep AL2023 compatibility and IMDSv2 token usage pattern from [LAB6/userdata/web.sh](../LAB6/userdata/web.sh).

## Known integration nuances
- ALB target group currently receives traffic from both ASG instances and standalone `aws_instance.web`; preserve or intentionally refactor this dual-registration behavior.
- `terraform.tfvars` currently includes permissive/placeholder SSH CIDR (`0.0.0.0/32`); treat as lab input, not a secure default.
- `secrets.tf` stores a hardcoded SecureString value for lab purposes; avoid broad secret-management redesign unless explicitly requested.
