variable "target_ids" {
  description = "Organizational units or accounts that get these policies. Start with a test account."
  type        = set(string)
}

variable "organization_id" {
  description = "ID of the AWS organization."
  type        = string
}

variable "allowed_regions" {
  description = "Regions where workloads may run. Include us-east-1 if you use CloudFront or global services."
  type        = list(string)
}

variable "admin_role_arns" {
  description = "Roles that manage security settings. Wildcards are allowed for the account ID."
  type        = list(string)
}

variable "log_bucket_arns" {
  description = "Log buckets that nobody else may change or empty."
  type        = list(string)
}

variable "log_key_arns" {
  description = "Keys that encrypt the logs. Without them the logs cannot be read."
  type        = list(string)

  validation {
    condition     = length(var.log_key_arns) > 0
    error_message = "Set at least one key, such as kms_key_arn from the logging module."
  }
}
