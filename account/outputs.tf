output "config_role_arn" {
  description = "Role that AWS Config uses to read resources."
  value       = aws_iam_service_linked_role.config.arn
}
