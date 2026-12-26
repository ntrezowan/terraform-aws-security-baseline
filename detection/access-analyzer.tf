# Finds buckets, roles, keys, and other resources shared outside the account.
resource "aws_accessanalyzer_analyzer" "external" {
  analyzer_name = "${var.name}-external-access"
  type          = "ACCOUNT"
}
