variable "aws_region" {
  default = "us-west-2"
}

variable "profile" {
  description = "AWS CLI profile name"
  type        = string
  default     = "asdme"
}

variable "project_name" {
  default = "asdme-b2c"
}

variable "vpc_name" {
  description = "Name of the existing LZA VPC (e.g., Prod-VPC or Development-VPC)"
  default     = "Development-VPC"
}

variable "subnet_prefix" {
  description = "Subnet name prefix matching LZA naming (e.g., Prod or Development)"
  default     = "Development"
}

variable "key_pair_name" {
  description = "EC2 key pair name for SSH access"
  type        = string
}

variable "s3_bucket_name" {
  default = "asd-infinitra"
}

variable "db_name" {
  default = "asdme_db"
}

variable "db_username" {
  default = "postgres"
}

variable "db_password" {
  description = "RDS master password"
  type        = string
  sensitive   = true
}

variable "environment" {
  description = "Environment tag (Development, Staging, Production)"
  default     = "Development"
}

variable "owner" {
  description = "Owner tag"
  default     = "aws-admins"
}

variable "multi_az" {
  description = "Enable Multi-AZ for RDS"
  type        = bool
  default     = false
}

variable "ssm_kms_key_arns" {
  description = "KMS key ARNs for SSM session encryption"
  type        = list(string)
  default     = []
}

# --- Mandatory tags required by LZA SCP ---

locals {
  common_tags = {
    Environment        = var.environment
    Application        = var.project_name
    Owner              = var.owner
    DataClassification = "Confidential"
  }
}
