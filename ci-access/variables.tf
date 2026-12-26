variable "name" {
  description = "Prefix for role names."
  type        = string
  default     = "terraform"
}

variable "plan_subjects" {
  description = "Exact GitHub subjects that may plan, such as repo:example-org@123/infra@456:pull_request."
  type        = list(string)
}

variable "apply_subjects" {
  description = "Exact GitHub subjects that may apply, such as repo:example-org@123/infra@456:environment:production."
  type        = list(string)
}

variable "state_bucket_arn" {
  description = "Bucket that stores Terraform state."
  type        = string
}

variable "apply_policy_arns" {
  description = "Policies the apply role needs. Avoid AdministratorAccess."
  type        = set(string)
}

variable "permissions_boundary_arn" {
  description = "Upper limit on what the apply role can do."
  type        = string
}
