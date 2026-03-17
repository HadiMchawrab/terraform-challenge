# ─── Bastion Host ───
resource "aws_instance" "bastion" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public[0].id
  vpc_security_group_ids      = [aws_security_group.bastion.id]
  key_name                    = var.key_name
  associate_public_ip_address = true

  tags = {
    Name = "bastion-host"
  }
}

# ─── Web Tier Launch Template ───
resource "aws_launch_template" "web" {
  name_prefix   = "web-tier-"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type
  key_name      = var.key_name

  vpc_security_group_ids = [aws_security_group.web.id]

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_ssm_profile.name
  }

  user_data = base64encode(replace(
    file("${path.module}/userdata/web.sh"),
    "BACKEND_IP:3000",
    "${aws_lb.internal.dns_name}"
  ))

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "web-tier"
    }
  }
}

# ─── Web Tier Auto Scaling Group ───
resource "aws_autoscaling_group" "web" {
  name                = "web-tier-asg"
  min_size            = 1
  max_size            = 4
  desired_capacity    = 2
  vpc_zone_identifier = aws_subnet.public[*].id
  target_group_arns   = [aws_lb_target_group.web.arn]

  launch_template {
    id      = aws_launch_template.web.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "web-tier"
    propagate_at_launch = true
  }
}

# ─── Backend Tier Launch Template ───
resource "aws_launch_template" "backend" {
  name_prefix   = "backend-tier-"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type
  key_name      = var.key_name

  vpc_security_group_ids = [aws_security_group.backend.id]

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_ssm_profile.name
  }

  user_data = base64encode(file("${path.module}/userdata/backend.sh"))

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "backend-tier"
    }
  }
}

# ─── Backend Tier Auto Scaling Group ───
resource "aws_autoscaling_group" "backend" {
  name                = "backend-tier-asg"
  min_size            = 1
  max_size            = 3
  desired_capacity    = 2
  vpc_zone_identifier = aws_subnet.private[*].id
  target_group_arns   = [aws_lb_target_group.backend.arn]

  launch_template {
    id      = aws_launch_template.backend.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "backend-tier"
    propagate_at_launch = true
  }
}
