# ─── Application Load Balancer Web ───
resource "aws_lb" "web" {
    name = "Lab-ALB-Web"
    internal = false
    load_balancer_type = "application"
    security_groups = [aws_security_group.alb.id]
    subnets = [aws_subnet.public_1.id, aws_subnet.public_2.id]
    tags = { Name = "Lab-ALB-Web" }
}

# ─── Target Group Web ───
resource "aws_lb_target_group" "web" {
    name = "Lab-TG-Web"
    port = 80
    protocol = "HTTP"
    vpc_id = aws_vpc.main.id
    health_check {
        path = "/"
        protocol = "HTTP"
        healthy_threshold = 2
        unhealthy_threshold = 2
        timeout = 5
        interval = 10
    }
    tags = { Name = "Lab-TG-Web" }
}

# ─── Register the web server with the target group ───
resource "aws_lb_target_group_attachment" "web" {
    target_group_arn = aws_lb_target_group.web.arn
    target_id = aws_instance.web.id
    port = 80
}

# ─── Web Listener ───
resource "aws_lb_listener" "web" {
    load_balancer_arn = aws_lb.web.arn
    port = 80
    protocol = "HTTP"
    default_action {
        type = "forward"
        target_group_arn = aws_lb_target_group.web.arn
    }
}

# ─── Application Load Balancer Backend ───
resource "aws_lb" "backend" {
    name = "Lab-ALB-Backend"
    internal = true
    load_balancer_type = "application"
    security_groups = [aws_security_group.alb.id]
    subnets = [aws_subnet.private_1.id, aws_subnet.private_2.id]
    tags = { Name = "Lab-ALB-Backend" }
}

# ─── Target Group ───
resource "aws_lb_target_group" "backend" {
    name = "Lab-TG-backend"
    port = 3000
    protocol = "TCP"
    vpc_id = aws_vpc.main.id
    health_check {
        path = "/api/health"
        protocol = "HTTP"
        healthy_threshold = 2
        unhealthy_threshold = 2
        timeout = 5
        interval = 10
    }
    tags = { Name = "Lab-TG-Backend" }
}

# ─── Register the backend server with the target group ───
resource "aws_lb_target_group_attachment" "backend" {
    target_group_arn = aws_lb_target_group.backend.arn
    target_id = aws_instance.backend.id
    port = 3000
}

# ─── Listener ───
resource "aws_lb_listener" "backend" {
    load_balancer_arn = aws_lb.backend.arn
    port = 3000
    protocol = "TCP"
    default_action {
        type = "forward"
        target_group_arn = aws_lb_target_group.backend.arn
    }
}
