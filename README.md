# Terraform AWS Security Baseline

- `account`: public S3 block, password policy, and unused access checks
- `region-defaults`: disk encryption, IMDSv2, and no public snapshots or images
- `logging`: CloudTrail, encrypted log bucket, and alerts
- `detection`: GuardDuty, Security Hub, AWS Config, Inspector, and Access Analyzer
- `network`: three-tier VPC, flow logs, and private endpoints
- `waf`: managed rules and rate limiting
- `organization`: service and resource control policies
- `ci-access`: GitHub Actions sign-in without stored keys

## Before you use it

Needs Terraform 1.9 or later and AWS provider 6.70 or later in version 6. Each folder is a module that you call from your own configuration.

Apply them in this order, because later modules use outputs from earlier ones:

1. `account` and `logging`
2. `region-defaults` and `detection`, once in each Region you use
3. `network` and `waf`
4. `organization`, from the management account. Start with a test account in `target_ids`.

`ci-access` does not depend on the others.

Most of these services cost money, mainly GuardDuty, Security Hub, AWS Config, Inspector, WAF, NAT gateways, and private endpoints. Check the prices before you turn them on.
