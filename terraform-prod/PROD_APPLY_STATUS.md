# Production Terraform Apply - Status

**Date:** June 4, 2026  
**Account:** 885703010550 (Production)  
**Region:** us-west-2  
**Directory:** `terraform-prod/`

---

## ✅ Successfully Created

| # | Resource | ID/Value |
|---|----------|----------|
| 1 | S3 Bucket | asd-infinitra-prod |
| 2 | S3 Encryption | KMS + Bucket Key |
| 3 | S3 Versioning | Enabled |
| 4 | S3 Public Access Block | All blocked |
| 5 | S3 Bucket Policy | CloudFront OAC read |
| 6 | S3 frontend.env | secrets/frontend.env (auto-generated) |
| 7 | S3 admin.env | secrets/admin.env (auto-generated) |
| 8 | IAM Role | asdme-prod-ec2-role |
| 9 | IAM Instance Profile | asdme-prod-ec2-profile |
| 10 | IAM Policy (S3) | asdme-prod-s3-access |
| 11 | IAM Policy (RDS) | asdme-prod-rds-iam-auth |
| 12 | IAM Policy (SSM) | AmazonSSMManagedInstanceCore |
| 13 | Security Group (ALB) | sg-01bb60c2abcbde6fe |
| 14 | Security Group (EC2) | sg-06de87819acfa8152 |
| 15 | Security Group (RDS) | sg-0b90016639bedf5d5 |
| 16 | ALB | internal-asdme-prod-alb-906379966.us-west-2.elb.amazonaws.com |
| 17 | ALB Target Group | asdme-prod-backend-tg |
| 18 | ALB Listener | Port 80, default 404 |
| 19 | ALB Rule | /api/* → backend TG |
| 20 | Launch Template | lt-0f6d6d805b8ec6156 |
| 21 | DB Subnet Group | asdme-prod-db-subnet |
| 22 | RDS PostgreSQL | asdme-prod-db.cfmky82ia6m9.us-west-2.rds.amazonaws.com:5432 (Multi-AZ) |
| 23 | CloudFront Function | asdme-prod-url-rewrite |
| 24 | CloudFront OAC | E2WJZ75L6RFFLJ |
| 25 | VPC Origin | vo_9TNTCmqffT9FOQcmhIlTpi |
| 26 | CloudFront (Admin) | https://d1p5kkzh31zdyv.cloudfront.net (E2NZK4SG9BG66O) |
| 27 | CloudFront (Frontend) | https://d3llzaxyspzfo5.cloudfront.net (E1AC59B1KANQCE) |

---

## ❌ Failed (1 resource)

### EC2 Instance (`aws_instance.backend`)

**Error:** `ec2:RunInstances` denied by SCP `EnforceProdDataClassificationTag` (policy: `p-oha8f8n0`)

**Root Cause (confirmed via manual testing):**

The SCP has:
```json
{
  "Sid": "EnforceProdDataClassificationTag",
  "Effect": "Deny",
  "Action": ["ec2:RunInstances"],
  "Resource": "*",
  "Condition": {
    "Null": { "aws:RequestTag/DataClassification": "true" }
  }
}
```

The problem: `Resource: *` means RunInstances is evaluated against ALL resources in the API call — including **existing** resources (security groups, subnets, AMI, VPC). For existing resources, `aws:RequestTag/DataClassification` is always NULL (you're not tagging them, just referencing them). So the Deny always triggers.

This is NOT fixable from our side. The SCP needs to be scoped to `Resource: arn:aws:ec2:*:*:instance/*` (only new instances) instead of `*`.

**Tested manually:**
- ❌ With launch template + explicit tags on instance/volume/eni → same error on SG
- ❌ Without launch template, bare minimum + all tags → same error on default VPC SG
- The error always references a security group, confirming the `Resource: *` issue

**Resolution options (requires org admin):**
1. Fix SCP: Change `Resource: "*"` to `Resource: "arn:aws:ec2:*:*:instance/*"` in the `EnforceProdDataClassificationTag` statement
2. Add SSO role to exception: Add `arn:aws:iam::*:role/AWSReservedSSO_AdministratorAccess_*` to the `ArnNotLike` condition
3. Create a custom role named `aws-accelerator-asdme-*` that matches the exception pattern

---

## Production URLs

| Service | URL |
|---------|-----|
| Admin | https://d1p5kkzh31zdyv.cloudfront.net |
| Frontend | https://d3llzaxyspzfo5.cloudfront.net |
| Backend API | via /api/* on both CF distributions |
| RDS | asdme-prod-db.cfmky82ia6m9.us-west-2.rds.amazonaws.com:5432 |
| S3 | asd-infinitra-prod |

---

## Remaining Steps After EC2 Fix

1. Fix EC2 SCP issue (may need org admin to whitelist SSO role, or check full SCP)
2. Upload backend.env + vonage key to `s3://asd-infinitra-prod/secrets/`
3. Deploy backend on EC2 via SSM
4. Build & deploy Frontend UI
5. Build & deploy Admin UI
6. Verify end-to-end
