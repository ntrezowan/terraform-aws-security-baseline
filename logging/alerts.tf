# Sends an alert when high-risk activity shows up in CloudTrail.
locals {
  alerts = {
    root-account-used = {
      threshold = 1
      pattern   = "{ $.userIdentity.type = \"Root\" && $.userIdentity.invokedBy NOT EXISTS && $.eventType != \"AwsServiceEvent\" }"
    }
    console-login-without-mfa = {
      threshold = 1
      pattern   = "{ $.eventName = \"ConsoleLogin\" && $.userIdentity.type = \"IAMUser\" && $.additionalEventData.MFAUsed != \"Yes\" && $.responseElements.ConsoleLogin = \"Success\" }"
    }
    console-login-failures = {
      threshold = 5
      pattern   = "{ $.eventName = \"ConsoleLogin\" && $.errorMessage = \"Failed authentication\" }"
    }
    unauthorized-calls = {
      threshold = 20
      pattern   = "{ $.errorCode = \"*UnauthorizedOperation\" || $.errorCode = \"AccessDenied*\" }"
    }
    logging-changed = {
      threshold = 1
      pattern   = "{ $.eventName = \"StopLogging\" || $.eventName = \"DeleteTrail\" || $.eventName = \"UpdateTrail\" || $.eventName = \"PutEventSelectors\" || $.eventName = \"DeleteFlowLogs\" }"
    }
    detection-disabled = {
      threshold = 1
      pattern   = "{ $.eventName = \"DeleteDetector\" || $.eventName = \"UpdateDetector\" || $.eventName = \"DisableSecurityHub\" || $.eventName = \"StopConfigurationRecorder\" || $.eventName = \"DeleteAnalyzer\" }"
    }
    access-key-created = {
      threshold = 1
      pattern   = "{ $.eventSource = \"iam.amazonaws.com\" && $.eventName = \"CreateAccessKey\" }"
    }
    kms-key-disabled = {
      threshold = 1
      pattern   = "{ $.eventSource = \"kms.amazonaws.com\" && ($.eventName = \"DisableKey\" || $.eventName = \"ScheduleKeyDeletion\") }"
    }
  }
}

resource "aws_cloudwatch_log_metric_filter" "alerts" {
  for_each = local.alerts

  name           = "${var.name}-${each.key}"
  log_group_name = aws_cloudwatch_log_group.trail.name
  pattern        = each.value.pattern

  metric_transformation {
    name      = each.key
    namespace = "SecurityBaseline"
    value     = "1"
  }
}

resource "aws_cloudwatch_metric_alarm" "alerts" {
  for_each = local.alerts

  alarm_name          = "${var.name}-${each.key}"
  alarm_description   = "CloudTrail matched ${each.key}"
  namespace           = "SecurityBaseline"
  metric_name         = each.key
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  threshold           = each.value.threshold
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]
}

resource "aws_sns_topic" "alerts" {
  name              = "${var.name}-alerts"
  kms_master_key_id = aws_kms_key.logs.arn
}

resource "aws_sns_topic_subscription" "email" {
  for_each = var.alert_emails

  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = each.value
}

resource "aws_sns_topic_policy" "alerts" {
  arn    = aws_sns_topic.alerts.arn
  policy = data.aws_iam_policy_document.topic.json
}

data "aws_iam_policy_document" "topic" {
  statement {
    sid       = "CloudWatchAlarms"
    actions   = ["sns:Publish"]
    resources = [aws_sns_topic.alerts.arn]

    principals {
      type        = "Service"
      identifiers = ["cloudwatch.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [local.account_id]
    }
  }

  statement {
    sid       = "EventBridgeRules"
    actions   = ["sns:Publish"]
    resources = [aws_sns_topic.alerts.arn]

    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com"]
    }
  }
}
