output "admin_url" {
  value = "https://${aws_cloudfront_distribution.admin.domain_name}"
}

output "frontend_url" {
  value = "https://${aws_cloudfront_distribution.frontend.domain_name}"
}

output "alb_dns_name" {
  value = aws_lb.main.dns_name
}

output "ec2_instance_id" {
  value = aws_instance.backend.id
}

output "ec2_private_ip" {
  value = aws_instance.backend.private_ip
}

output "rds_endpoint" {
  value = aws_db_instance.postgres.endpoint
}

output "s3_bucket_url" {
  value = "https://${var.s3_bucket_name}.s3.${var.aws_region}.amazonaws.com"
}

output "vpc_id" {
  value = data.aws_vpc.workload.id
}
