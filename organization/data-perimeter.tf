# Keeps data inside the organization, even if someone writes a bucket or key policy that is too open.
# Partners that need access must be added as an exception before you attach this.
data "aws_iam_policy_document" "data_perimeter" {
  statement {
    sid       = "DenyOutsideOrganization"
    effect    = "Deny"
    actions   = ["kms:*", "s3:*", "secretsmanager:*", "sqs:*"]
    resources = ["*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    condition {
      test     = "StringNotEqualsIfExists"
      variable = "aws:PrincipalOrgID"
      values   = [var.organization_id]
    }

    condition {
      test     = "BoolIfExists"
      variable = "aws:PrincipalIsAWSService"
      values   = ["false"]
    }
  }

  statement {
    sid       = "DenyInsecureTransport"
    effect    = "Deny"
    actions   = ["s3:*", "secretsmanager:*", "sqs:*"]
    resources = ["*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    condition {
      test     = "BoolIfExists"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_organizations_policy" "data_perimeter" {
  name        = "data-perimeter"
  description = "Blocks access to data from outside the organization"
  type        = "RESOURCE_CONTROL_POLICY"
  content     = data.aws_iam_policy_document.data_perimeter.minified_json
}

resource "aws_organizations_policy_attachment" "data_perimeter" {
  for_each = var.target_ids

  policy_id = aws_organizations_policy.data_perimeter.id
  target_id = each.value
}
