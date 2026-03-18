output "vpc_id" {
    description = "ID of the VPC"
    value = aws_vpc.main.id
}

output "alb_dns_name" {
    description = "DNS name of the Application Load Balancer"
    value = aws_lb.web.dns_name
}

output "private_alb_dns_name" {
    description = "DNS name of the Application Load Balancer"
    value = aws_lb.backend.dns_name
}

output "bastion_public_ip" {
    description = "Public IP of the bastion host"
    value = aws_instance.bastion.public_ip
}

output "db_password_ssm_path" {
    description = "SSM path for the database password"
    value = aws_ssm_parameter.db_password.name
}

output "db_host_ssm_path" {
    description = "SSM path for the database host"
    value = aws_ssm_parameter.db_host.name
}
