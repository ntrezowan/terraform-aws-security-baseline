variable "name" {
  description = "Name of the web ACL."
  type        = string
}

variable "block" {
  description = "Block bad requests. Keep false to count them first and find false positives."
  type        = bool
  default     = false
}

variable "rate_limit" {
  description = "Requests allowed from one IP address in five minutes."
  type        = number
  default     = 2000
}

variable "protected_resources" {
  description = "Load balancers or API stages to protect, as a map of name to ARN."
  type        = map(string)
  default     = {}
}

variable "kms_key_arn" {
  description = "Key that encrypts WAF logs."
  type        = string
}
