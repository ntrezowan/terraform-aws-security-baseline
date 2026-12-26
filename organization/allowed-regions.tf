# Blocks activity outside approved Regions. Global services are exempt because they run from us-east-1.
data "aws_iam_policy_document" "allowed_regions" {
  statement {
    sid    = "DenyOtherRegions"
    effect = "Deny"
    not_actions = [
      "account:*",
      "budgets:*",
      "ce:*",
      "cloudfront:*",
      "globalaccelerator:*",
      "health:*",
      "iam:*",
      "organizations:*",
      "route53:*",
      "route53domains:*",
      "s3:GetAccountPublicAccessBlock",
      "s3:ListAllMyBuckets",
      "s3:PutAccountPublicAccessBlock",
      "shield:*",
      "sts:*",
      "support:*",
      "trustedadvisor:*",
      "waf:*",
      "wafv2:*",
    ]
    resources = ["*"]

    condition {
      test     = "StringNotEquals"
      variable = "aws:RequestedRegion"
      values   = var.allowed_regions
    }

    condition {
      test     = "ArnNotLike"
      variable = "aws:PrincipalArn"
      values   = var.admin_role_arns
    }
  }
}

resource "aws_organizations_policy" "allowed_regions" {
  name        = "allowed-regions"
  description = "Limits workloads to approved Regions"
  type        = "SERVICE_CONTROL_POLICY"
  content     = data.aws_iam_policy_document.allowed_regions.minified_json
}

resource "aws_organizations_policy_attachment" "allowed_regions" {
  for_each = var.target_ids

  policy_id = aws_organizations_policy.allowed_regions.id
  target_id = each.value
}
