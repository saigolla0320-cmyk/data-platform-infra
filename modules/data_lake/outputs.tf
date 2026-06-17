output "bucket_names" {
  description = "Map of layer name to bucket name"
  value       = { for k, b in aws_s3_bucket.layer : k => b.id }
}

output "bucket_arns" {
  description = "Map of layer name to bucket ARN"
  value       = { for k, b in aws_s3_bucket.layer : k => b.arn }
}

output "raw_bucket" {
  description = "Raw layer bucket name, handy for wiring up ingestion"
  value       = aws_s3_bucket.layer["raw"].id
}
