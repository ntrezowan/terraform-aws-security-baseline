variable "name" {
  description = "Prefix for resource names."
  type        = string
  default     = "security"
}

variable "retention_days" {
  description = "Days to keep logs in S3."
  type        = number
  default     = 400

  validation {
    condition     = var.retention_days > 90
    error_message = "Logs move to archive storage after 90 days, so keep them longer than that."
  }
}

variable "log_s3_object_events" {
  description = "Record every S3 object read and write. Adds cost on busy buckets."
  type        = bool
  default     = false
}

variable "alert_emails" {
  description = "Email addresses that receive security alerts."
  type        = set(string)
  default     = []
}
