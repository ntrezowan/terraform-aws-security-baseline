variable "name" {
  description = "Name of the VPC."
  type        = string
}

variable "cidr_block" {
  description = "Address range of the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "Two to four Availability Zones."
  type        = list(string)

  validation {
    condition     = length(var.availability_zones) >= 2 && length(var.availability_zones) <= 4
    error_message = "Use two to four Availability Zones."
  }
}

variable "log_bucket_arn" {
  description = "Bucket that receives VPC flow logs."
  type        = string
}

variable "interface_endpoints" {
  description = "AWS services reached privately. Each one is billed per hour in every Availability Zone."
  type        = set(string)
  default     = ["ecr.api", "ecr.dkr", "kms", "logs", "secretsmanager", "ssm", "ssmmessages", "sts"]
}
