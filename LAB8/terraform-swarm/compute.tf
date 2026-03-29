# Get latest Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# IAM Role for EC2 instances to access ECR
resource "aws_iam_role" "swarm_node" {
  name = "${var.project_name}-Swarm-Node-Role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
  })

  tags = {
    Name = "${var.project_name}-Swarm-Node-Role"
  }
}

# Attach ECR read-only policy
resource "aws_iam_role_policy_attachment" "ecr_readonly" {
  role       = aws_iam_role.swarm_node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

resource "aws_iam_role_policy" "swarm_ssm_access" {
  name = "${var.project_name}-Swarm-SSM-Access"
  role = aws_iam_role.swarm_node.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ssm:GetParameter",
          "ssm:GetParameters",
          "ssm:PutParameter"
        ]
        Resource = "arn:aws:ssm:${var.aws_region}:*:parameter${var.swarm_ssm_prefix}/*"
      }
    ]
  })
}

# Instance profile
resource "aws_iam_instance_profile" "swarm_node" {
  name = "${var.project_name}-Swarm-Node-Profile"
  role = aws_iam_role.swarm_node.name
}

# Swarm Manager
resource "aws_instance" "swarm_manager" {
  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = var.instance_type
  key_name               = var.key_name
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.swarm.id]
  iam_instance_profile   = aws_iam_instance_profile.swarm_node.name

  user_data = <<-EOF
    ${file("${path.module}/userdata/docker-install.sh")}
    ${templatefile("${path.module}/userdata/manager-init.sh", {
  aws_region       = var.aws_region
  ecr_region       = var.ecr_region
  app_image        = var.app_image
  swarm_ssm_prefix = var.swarm_ssm_prefix
})}
  EOF

  depends_on = [
    aws_iam_role_policy_attachment.ecr_readonly,
    aws_iam_role_policy.swarm_ssm_access
  ]

root_block_device {
  volume_size = 20
  volume_type = "gp3"
}

tags = {
  Name = "${var.project_name}-Manager"
  Role = "Manager"
}
}

# Swarm Worker 1
resource "aws_instance" "swarm_worker_1" {
  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = var.instance_type
  key_name               = var.key_name
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.swarm.id]
  iam_instance_profile   = aws_iam_instance_profile.swarm_node.name

  user_data = <<-EOF
    ${file("${path.module}/userdata/docker-install.sh")}
    ${templatefile("${path.module}/userdata/worker-join.sh", {
  aws_region       = var.aws_region
  ecr_region       = var.ecr_region
  app_image        = var.app_image
  swarm_ssm_prefix = var.swarm_ssm_prefix
})}
  EOF

  depends_on = [
    aws_instance.swarm_manager,
    aws_iam_role_policy_attachment.ecr_readonly,
    aws_iam_role_policy.swarm_ssm_access
  ]

root_block_device {
  volume_size = 20
  volume_type = "gp3"
}

tags = {
  Name = "${var.project_name}-Worker-1"
  Role = "Worker"
}
}

# Swarm Worker 2
resource "aws_instance" "swarm_worker_2" {
  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = var.instance_type
  key_name               = var.key_name
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.swarm.id]
  iam_instance_profile   = aws_iam_instance_profile.swarm_node.name

  user_data = <<-EOF
    ${file("${path.module}/userdata/docker-install.sh")}
    ${templatefile("${path.module}/userdata/worker-join.sh", {
  aws_region       = var.aws_region
  ecr_region       = var.ecr_region
  app_image        = var.app_image
  swarm_ssm_prefix = var.swarm_ssm_prefix
})}
  EOF

  depends_on = [
    aws_instance.swarm_manager,
    aws_iam_role_policy_attachment.ecr_readonly,
    aws_iam_role_policy.swarm_ssm_access
  ]

root_block_device {
  volume_size = 20
  volume_type = "gp3"
}

tags = {
  Name = "${var.project_name}-Worker-2"
  Role = "Worker"
}
}
