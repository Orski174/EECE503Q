# ─── Launch Template Web ───
resource "aws_launch_template" "web" {
    name_prefix = "Lab-LT-Web"
    image_id = data.aws_ami.amazon_linux.id
    instance_type = var.instance_type
    key_name = var.key_name
    vpc_security_group_ids = [aws_security_group.web.id]
    iam_instance_profile {
        name = aws_iam_instance_profile.ec2_ssm.name
    }
    user_data = base64encode(replace(
        file("${path.module}/userdata/web.sh"),
        "BACKEND_IP",
        aws_lb.backend.dns_name
    ))
    tag_specifications {
        resource_type = "instance"
        tags = { Name = "ASG-Web-Server" }
    }
}

# ─── Auto Scaling Group Web ───
resource "aws_autoscaling_group" "web" {
    name = "Lab-ASG-Web"
    desired_capacity = 2
    min_size = 1
    max_size = 4
    vpc_zone_identifier = [aws_subnet.public_1.id, aws_subnet.public_2.id]
    target_group_arns = [aws_lb_target_group.web.arn]
    launch_template {
        id = aws_launch_template.web.id
        version = "$Latest"
    }
    health_check_type = "ELB"
    health_check_grace_period = 300
    tag {
        key = "Name"
        value = "ASG-Web-Server"
        propagate_at_launch = true
    }
}

# ─── Scaling Policy (scale up when CPU > 70%) ───
resource "aws_autoscaling_policy" "scale_up_web" {
    name = "Lab-Scale-Up-Web"
    autoscaling_group_name = aws_autoscaling_group.web.name
    policy_type = "TargetTrackingScaling"
    target_tracking_configuration {
        predefined_metric_specification {
            predefined_metric_type = "ASGAverageCPUUtilization"
        }
        target_value = 70.0
    }
}

# ─── Launch Template Backend ───
resource "aws_launch_template" "backend" {
    name_prefix = "Lab-LT-Backend"
    image_id = data.aws_ami.amazon_linux.id
    instance_type = var.instance_type
    key_name = var.key_name
    vpc_security_group_ids = [aws_security_group.backend.id]
    iam_instance_profile {
        name = aws_iam_instance_profile.ec2_ssm.name
    }
    user_data = base64encode(file("userdata/backend.sh"))
    tag_specifications {
        resource_type = "instance"
        tags = { Name = "ASG-Backend-Server" }
    }
}

# ─── Auto Scaling Group Backend ───
resource "aws_autoscaling_group" "backend" {
    name = "Lab-ASG-Backend"
    desired_capacity = 2
    min_size = 1
    max_size = 3
    vpc_zone_identifier = [aws_subnet.private_1.id, aws_subnet.private_2.id]
    target_group_arns = [aws_lb_target_group.backend.arn]
    launch_template {
        id = aws_launch_template.backend.id
        version = "$Latest"
    }
    health_check_type = "ELB"
    health_check_grace_period = 120
    tag {
        key = "Name"
        value = "ASG-Backend-Server"
        propagate_at_launch = true
    }
}

# ─── Scaling Policy (scale up when CPU > 70%) Backend ───
resource "aws_autoscaling_policy" "scale_up_backend" {
    name = "Lab-Scale-Up-Backend"
    autoscaling_group_name = aws_autoscaling_group.backend.name
    policy_type = "TargetTrackingScaling"
    target_tracking_configuration {
        predefined_metric_specification {
            predefined_metric_type = "ASGAverageCPUUtilization"
        }
        target_value = 70.0
    }
}
