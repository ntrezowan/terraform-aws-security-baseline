# Sends high GuardDuty findings and critical Security Hub findings to the alert topic.
locals {
  finding_patterns = {
    guardduty-high = {
      source      = ["aws.guardduty"]
      detail-type = ["GuardDuty Finding"]
      detail = {
        severity = [{ numeric = [">=", 7] }]
      }
    }
    security-hub-critical = {
      source      = ["aws.securityhub"]
      detail-type = ["Security Hub Findings - Imported"]
      detail = {
        findings = {
          ProductName = [{ anything-but = "GuardDuty" }]
          RecordState = ["ACTIVE"]
          Severity    = { Label = ["CRITICAL"] }
          Workflow    = { Status = ["NEW"] }
        }
      }
    }
  }

  alert_rules = { for name, pattern in local.finding_patterns : name => jsonencode(pattern) if var.send_alerts }
}

resource "aws_cloudwatch_event_rule" "findings" {
  for_each = local.alert_rules

  name          = "${var.name}-${each.key}"
  event_pattern = each.value
}

resource "aws_cloudwatch_event_target" "findings" {
  for_each = local.alert_rules

  rule = aws_cloudwatch_event_rule.findings[each.key].name
  arn  = var.alert_topic_arn
}
