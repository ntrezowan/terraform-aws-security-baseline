# Blocks root use, leaving the organization, long-lived IAM users, and EC2 instances without IMDSv2.
data "aws_partition" "current" {}

data "aws_iam_policy_document" "account_guardrails" {
  statement {
    sid       = "DenyLeavingOrganization"
    effect    = "Deny"
    actions   = ["organizations:LeaveOrganization"]
    resources = ["*"]
  }

  statement {
    sid       = "DenyRootUser"
    effect    = "Deny"
    actions   = ["*"]
    resources = ["*"]

    condition {
      test     = "ArnLike"
      variable = "aws:PrincipalArn"
      values   = ["arn:*:iam::*:root"]
    }
  }

  statement {
    sid       = "DenyIamUsers"
    effect    = "Deny"
    actions   = ["iam:CreateAccessKey", "iam:CreateLoginProfile", "iam:CreateUser"]
    resources = ["*"]

    condition {
      test     = "ArnNotLike"
      variable = "aws:PrincipalArn"
      values   = var.admin_role_arns
    }
  }

  statement {
    sid       = "RequireImdsv2"
    effect    = "Deny"
    actions   = ["ec2:RunInstances"]
    resources = ["arn:${data.aws_partition.current.partition}:ec2:*:*:instance/*"]

    condition {
      test     = "StringNotEquals"
      variable = "ec2:MetadataHttpTokens"
      values   = ["required"]
    }
  }

  statement {
    sid       = "KeepImdsv2"
    effect    = "Deny"
    actions   = ["ec2:ModifyInstanceMetadataOptions"]
    resources = ["*"]

    condition {
      test     = "ArnNotLike"
      variable = "aws:PrincipalArn"
      values   = var.admin_role_arns
    }
  }
}

resource "aws_organizations_policy" "account_guardrails" {
  name        = "account-guardrails"
  description = "Blocks high-risk account actions"
  type        = "SERVICE_CONTROL_POLICY"
  content     = data.aws_iam_policy_document.account_guardrails.minified_json
}

resource "aws_organizations_policy_attachment" "account_guardrails" {
  for_each = var.target_ids

  policy_id = aws_organizations_policy.account_guardrails.id
  target_id = each.value
}
