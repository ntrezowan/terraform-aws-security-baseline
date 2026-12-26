variable "name" {
  description = "Prefix for resource names."
  type        = string
  default     = "security"
}

variable "security_contact" {
  description = "Person or team that AWS contacts about security issues."
  type = object({
    name  = string
    title = string
    email = string
    phone = string
  })
}
