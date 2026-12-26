# Safe EC2 defaults. Apply in every Region you use.
# Encrypts new disks, requires IMDSv2, and blocks public snapshots and machine images.
resource "aws_ebs_encryption_by_default" "main" {
  enabled = true
}

resource "aws_ebs_snapshot_block_public_access" "main" {
  state = "block-all-sharing"
}

resource "aws_ec2_image_block_public_access" "main" {
  state = "block-new-sharing"
}

resource "aws_ec2_instance_metadata_defaults" "main" {
  http_endpoint               = "enabled"
  http_tokens                 = "required"
  http_put_response_hop_limit = 2
}
