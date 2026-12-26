output "log_bucket_name" {
  description = "Bucket that stores all security logs."
  value       = aws_s3_bucket.logs.id

  depends_on = [aws_s3_bucket_policy.logs]
}

output "log_bucket_arn" {
  description = "ARN of the log bucket."
  value       = aws_s3_bucket.logs.arn

  depends_on = [aws_s3_bucket_policy.logs]
}

output "kms_key_arn" {
  description = "Key that encrypts logs and alerts."
  value       = aws_kms_key.logs.arn
}

output "alert_topic_arn" {
  description = "Topic that receives security alerts."
  value       = aws_sns_topic.alerts.arn

  depends_on = [aws_sns_topic_policy.alerts]
}
