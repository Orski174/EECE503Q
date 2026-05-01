variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "eu-north-1"
}

variable "project_name" {
  description = "Project name for resource tagging"
  type        = string
  default     = "LAB8-Swarm"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.8.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for public subnet"
  type        = string
  default     = "10.8.1.0/24"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "SSH key pair name"
  type        = string
}

variable "my_ip" {
  description = "Your IP address for SSH access (CIDR format)"
  type        = string
}

variable "app_image" {
  description = "Full container image URI to deploy in Swarm (e.g. 123456789012.dkr.ecr.us-east-1.amazonaws.com/lab8-docker-app:v1)"
  type        = string
}

variable "ecr_region" {
  description = "AWS region where the app image repository exists"
  type        = string
  default     = "eu-north-1"
}

variable "swarm_ssm_prefix" {
  description = "SSM parameter prefix used to share Swarm bootstrap data"
  type        = string
  default     = "/lab8/swarm"
}

variable "bootstrap_wait_seconds" {
  description = "How long Terraform should wait before checking userdata bootstrap status in SSM"
  type        = number
  default     = 600
}
