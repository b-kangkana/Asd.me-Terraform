# S3 â€” Terraform's AWS provider doesn't send tags in the CreateBucket API call.
# The SCP requires aws:RequestTag at creation time.
# Solution: create via CLI, then use aws_s3_bucket_* resources for configuration.

resource "terraform_data" "s3_bucket" {
  input = var.s3_bucket_name

  provisioner "local-exec" {
    interpreter = ["C:/Program Files/Git/bin/bash.exe", "-c"]
    command     = <<-EOT
      aws s3api create-bucket \
        --bucket ${var.s3_bucket_name} \
        --region ${var.aws_region} \
        --profile ${var.profile} \
        --create-bucket-configuration '{"LocationConstraint":"${var.aws_region}"}' || true

      aws s3api put-bucket-tagging \
        --bucket ${var.s3_bucket_name} \
        --tagging '{"TagSet":[${join(",", [for k, v in local.common_tags : "{\"Key\":\"${k}\",\"Value\":\"${v}\"}"])}]}' \
        --profile ${var.profile} \
        --region ${var.aws_region} || true
    EOT
  }

  provisioner "local-exec" {
    when        = destroy
    interpreter = ["C:/Program Files/Git/bin/bash.exe", "-c"]
    command     = "aws s3 rb s3://${self.input} --force || true"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "media" {
  bucket = var.s3_bucket_name

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "aws:kms"
    }
    bucket_key_enabled = true
  }

  depends_on = [terraform_data.s3_bucket]
}

resource "aws_s3_bucket_versioning" "media" {
  bucket = var.s3_bucket_name
  versioning_configuration {
    status = "Enabled"
  }

  depends_on = [terraform_data.s3_bucket]
}

resource "aws_s3_bucket_public_access_block" "media" {
  bucket                  = var.s3_bucket_name
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true

  depends_on = [terraform_data.s3_bucket]
}

# Data source for referencing bucket in other resources
data "aws_s3_bucket" "media" {
  bucket     = var.s3_bucket_name
  depends_on = [terraform_data.s3_bucket]
}
