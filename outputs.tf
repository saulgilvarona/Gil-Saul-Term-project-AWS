
output "wordpress_url" {
  value = "http://${aws_lb.wordpress.dns_name}"
}

output "rds_endpoint" {
  value = aws_db_instance.wordpress.address
}

output "s3_bucket" {
  value = aws_s3_bucket.wordpress_media.bucket
}
