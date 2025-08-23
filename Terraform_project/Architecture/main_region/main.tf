provider "aws" {
  region = "us-east-1"
}

module "vpc" {
  source   = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/VPC?ref=main"
  vpc_cidr = var.vpc_cidr
  vpc_name = var.vpc_name
}

module "public_subnet" {
  source                  = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/Subnet?ref=main"
  vpc_id                  = module.vpc.vpc_id
  subnet_cidr             = var.subnet_cidr_public
  availability_zone       = var.availability_zone_public
  map_public_ip_on_launch = var.map_public_ip_on_launch_public
  subnet_name             = var.public_subnet_name
}
module "private_subnet_app1" {
  source                  = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/Subnet?ref=main"
  vpc_id                  = module.vpc.vpc_id
  subnet_cidr             = var.subnet_cidr_private_app1
  availability_zone       = var.availability_zone_private_app1
  map_public_ip_on_launch = var.map_public_ip_on_launch_private
  subnet_name             = var.private_subnet_name_app1
}
module "private_subnet_app2" {
  source                  = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/Subnet?ref=main"
  vpc_id                  = module.vpc.vpc_id
  subnet_cidr             = var.subnet_cidr_private_app2
  availability_zone       = var.availability_zone_private_app2
  map_public_ip_on_launch = var.map_public_ip_on_launch_private
  subnet_name             = var.private_subnet_name_app2
}
module "private_subnet_db1" {
  source                  = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/Subnet?ref=main"
  vpc_id                  = module.vpc.vpc_id
  subnet_cidr             = var.subnet_cidr_private_db1
  availability_zone       = var.availability_zone_private_db1
  map_public_ip_on_launch = var.map_public_ip_on_launch_private
  subnet_name             = var.private_subnet_name_db1
}
module "private_subnet_db2" {
  source                  = "git::ssh://git@github.com/Srivenkata8098/Terraform.git//module/Subnet?ref=main"
  vpc_id                  = module.vpc.vpc_id
  subnet_cidr             = var.subnet_cidr_private_db2
  availability_zone       = var.availability_zone_private_db2
  map_public_ip_on_launch = var.map_public_ip_on_launch_private
  subnet_name             = var.private_subnet_name_db2
}
resource "aws_internet_gateway" "igw" {
  vpc_id = module.vpc.vpc_id
  tags = {
    Name = "my-igw"
  }
}
resource "aws_route_table" "igw" {
  vpc_id = module.vpc.vpc_id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
}
resource "aws_route_table_association" "public_subnet" {
  subnet_id      = module.public_subnet.subnet_id
  route_table_id = aws_route_table.igw.id
}
resource "aws_eip" "eip" {
  domain = "vpc"
  tags = {
    Name = "my-nat-eip"
  }
}
resource "aws_nat_gateway" "nat" {
  subnet_id     = module.public_subnet.subnet_id
  allocation_id = aws_eip.eip.id
  depends_on    = [aws_internet_gateway.igw]
}
resource "aws_route_table" "nat" {
  vpc_id = module.vpc.vpc_id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
  }
}
resource "aws_route_table_association" "private_subnet_app1" {
  subnet_id      = module.private_subnet_app1.subnet_id
  route_table_id = aws_route_table.nat.id
  depends_on     = [aws_nat_gateway.nat]
}
resource "aws_route_table_association" "private_subnet_app2" {
  subnet_id      = module.private_subnet_app2.subnet_id
  route_table_id = aws_route_table.nat.id
  depends_on     = [aws_nat_gateway.nat]
}
resource "aws_lb" "public_lb" {
  name                       = "public-lb"
  internal                   = false
  load_balancer_type         = "application"
  security_groups            = [module.security_group_lb.security_group_id]
  subnets                    = [module.public_subnet.subnet_id]
  enable_deletion_protection = false
  tags = {
    Name = "public-lb"
  }
}
resource "aws_lb_target_group" "target" {
  name     = "web-target-group"
  port     = 80
  protocol = "HTTP"
  vpc_id   = module.vpc.vpc_id
  health_check {
    path                = "/"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
    protocol            = "HTTP"
  }
}
resource "aws_lb_listener" "listener" {
  load_balancer_arn = aws_lb.public_lb.arn
  port              = 80
  protocol          = "HTTP"
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.target.arn
  }
}
resource "aws_lb_target_group_attachment" "backend_instances_1" {
  target_group_arn = aws_lb_target_group.target.arn
  target_id        = module.private_1.instance_id
  port             = 80
}
resource "aws_lb_target_group_attachment" "backend_instances_2" {
  target_group_arn = aws_lb_target_group.target.arn
  target_id        = module.private_2.instance_id
  port             = 80
}
data "aws_launch_template" "asg_template" {
  name = "mytemplate"
}
resource "aws_autoscaling_group" "asg" {
  name                = "project-asg"
  min_size            = 1
  max_size            = 2
  desired_capacity    = 2
  vpc_zone_identifier = [module.private_subnet_app1.subnet_id, module.private_subnet_app2.subnet_id]
  target_group_arns   = [aws_lb_target_group.target.arn]
  launch_template {
    id      = data.aws_launch_template.asg_template.id
    version = data.aws_launch_template.asg_template.latest_version
  }

  tag {
    key                 = "Name"
    value               = "project-asg-instance"
    propagate_at_launch = true
  }
}

resource "aws_autoscaling_policy" "scale_out" {
  name                   = "scale-out-policy"
  scaling_adjustment     = 1
  adjustment_type        = "ChangeInCapacity"
  cooldown               = 300
  autoscaling_group_name = aws_autoscaling_group.asg.name
}

resource "aws_autoscaling_policy" "scale_in" {
  name                   = "scale-in-policy"
  scaling_adjustment     = -1
  adjustment_type        = "ChangeInCapacity"
  cooldown               = 300
  autoscaling_group_name = aws_autoscaling_group.asg.name
}

resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name          = "cpu-high-alarm"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "Alarm when CPU exceeds 80%"
  alarm_actions       = [aws_autoscaling_policy.scale_out.arn]
  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.asg.name
  }
}

resource "aws_cloudwatch_metric_alarm" "cpu_low" {
  alarm_name          = "cpu-low-alarm"
  comparison_operator = "LessThanOrEqualToThreshold"
  threshold           = 50
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  alarm_description   = "Alarm when CPU is below 50%"
  alarm_actions       = [aws_autoscaling_policy.scale_in.arn]
  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.asg.name
  }
}

