output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "external_alb_dns" {
  description = "DNS name of the external ALB"
  value       = aws_lb.external.dns_name
}

output "bastion_public_ip" {
  description = "Public IP of the bastion host"
  value       = aws_instance.bastion.public_ip
}

output "ssm_parameter_paths" {
  description = "SSM Parameter Store paths"
  value = [
    aws_ssm_parameter.db_password.name,
    aws_ssm_parameter.app_env.name
  ]
}

output "internal_alb_dns" {
  description = "DNS name of the internal ALB (bonus)"
  value       = aws_lb.internal.dns_name
}
