# ─── SSM Parameters ───
resource "aws_ssm_parameter" "db_password" {
  name  = "/twotier/db/password"
  type  = "SecureString"
  value = var.db_password

  tags = {
    Name = "db-password"
  }
}

resource "aws_ssm_parameter" "app_env" {
  name  = "/twotier/app/environment"
  type  = "String"
  value = var.app_env

  tags = {
    Name = "app-environment"
  }
}

# ─── IAM Role for EC2 to read SSM ───
resource "aws_iam_role" "ec2_ssm_role" {
  name = "ec2-ssm-read-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name = "ec2-ssm-role"
  }
}

resource "aws_iam_role_policy" "ssm_read_policy" {
  name = "ssm-read-policy"
  role = aws_iam_role.ec2_ssm_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ssm:GetParameter",
          "ssm:GetParameters",
          "ssm:GetParametersByPath"
        ]
        Resource = "arn:aws:ssm:*:*:parameter/twotier/*"
      }
    ]
  })
}

resource "aws_iam_instance_profile" "ec2_ssm_profile" {
  name = "ec2-ssm-profile"
  role = aws_iam_role.ec2_ssm_role.name
}
