variable "name" {
  description = "Prefix for resource names."
  type        = string
  default     = "security"
}

variable "log_bucket_name" {
  description = "Bucket that receives AWS Config history."
  type        = string
}

variable "kms_key_arn" {
  description = "Key that encrypts AWS Config history."
  type        = string
}

variable "config_role_arn" {
  description = "Role that AWS Config uses to read resources."
  type        = string
}

variable "record_global_resources" {
  description = "Record IAM resources. Turn on in one Region only."
  type        = bool
  default     = false
}

variable "send_alerts" {
  description = "Send serious findings to the alert topic. The topic must be in the same Region."
  type        = bool
  default     = true
}

variable "alert_topic_arn" {
  description = "Topic that receives serious findings."
  type        = string
  default     = null

  validation {
    condition     = !var.send_alerts || var.alert_topic_arn != null
    error_message = "Set alert_topic_arn, or set send_alerts to false."
  }
}
