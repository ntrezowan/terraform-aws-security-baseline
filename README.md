# Terraform AWS Security Baseline

- `account`: public S3 block, password policy, and unused access checks
- `region-defaults`: disk encryption, IMDSv2, and no public snapshots or images
- `logging`: CloudTrail, encrypted log bucket, and alerts
- `detection`: GuardDuty, Security Hub, AWS Config, Inspector, and Access Analyzer
- `network`: three-tier VPC, flow logs, and private endpoints
- `waf`: managed rules and rate limiting
- `organization`: service and resource control policies
- `ci-access`: GitHub Actions sign-in without stored keys
