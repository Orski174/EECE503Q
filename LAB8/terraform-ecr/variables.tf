variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "eu-north-1"
}

variable "repository_name" {
  description = "ECR repository name"
  type        = string
  default     = "lab8-docker-app"
}
