output "plan_role_arn" {
  description = "Read-only role for pull requests."
  value       = aws_iam_role.plan.arn
}

output "apply_role_arn" {
  description = "Role that applies approved changes."
  value       = aws_iam_role.apply.arn
}
