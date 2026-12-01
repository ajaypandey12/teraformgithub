
# Find Latest Amazon Linux 2023 AMI

data "aws_ami" "amazon_linux" {
  most_recent = true

  owners = ["amazon"]

  filter {
    name = "name"

    values = [
      "al2023-ami-*-x86_64"
    ]
  }

  filter {
    name = "virtualization-type"

    values = ["hvm"]
  }

  filter {
    name = "root-device-type"

    values = ["ebs"]
  }
}

# Launch Template

resource "aws_launch_template" "app" {
  name = "three-tier-launch-template"

  image_id = data.aws_ami.amazon_linux.id

  instance_type = "t3.micro"

  vpc_security_group_ids = [
    aws_security_group.ec2_sg.id
  ]

  user_data = base64encode(<<-EOF
    #!/bin/bash

    dnf update -y

    dnf install -y httpd

    systemctl enable httpd

    systemctl start httpd

    echo "<h1>Three Tier Architecture</h1>" > /var/www/html/index.html

    echo "<h2>Application Server</h2>" >> /var/www/html/index.html

    echo "<h3>Instance: $(hostname)</h3>" >> /var/www/html/index.html
  EOF
  )

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "three-tier-ec2"
    }
  }

  tags = {
    Name = "three-tier-launch-template"
  }
}

# Auto Scaling Group

resource "aws_autoscaling_group" "app_asg" {
  name = "three-tier-asg"

  min_size         = 2
  desired_capacity = 2
  max_size          = 4

  vpc_zone_identifier = [
    aws_subnet.private1.id,
    aws_subnet.private2.id
  ]

  target_group_arns = [
    aws_lb_target_group.app_tg.arn
  ]

  health_check_type         = "ELB"
  health_check_grace_period = 300

  launch_template {
    id = aws_launch_template.app.id

    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "three-tier-asg-instance"
    propagate_at_launch = true
  }

  depends_on = [
    aws_lb_listener.http,
    aws_route_table_association.private1,
    aws_route_table_association.private2
  ]
}

# CPU Target Tracking Scaling Policy

resource "aws_autoscaling_policy" "cpu_scaling" {
  name                   = "three-tier-cpu-scaling"
  autoscaling_group_name = aws_autoscaling_group.app_asg.name

  policy_type = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }

    target_value = 50.0
  }
}
