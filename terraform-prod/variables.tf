variable "aws_region" {
  default = "us-west-2"
}

variable "profile" {
  description = "AWS CLI profile name"
  type        = string
}

variable "project_name" {
  default = "asdme-prod"
}

variable "vpc_name" {
  description = "Name of the existing LZA VPC (e.g., Prod-VPC or Development-VPC)"
  type        = string
}

variable "subnet_prefix" {
  description = "Subnet name prefix matching LZA naming (e.g., Prod or Development)"
  type        = string
}

variable "s3_bucket_name" {
  default = "asd-infinitra-prod"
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

variable "key_pair_name" {
  description = "EC2 key pair name"
  type        = string
}

variable "environment" {
  description = "Environment tag (Development, Staging, Production)"
  type        = string
}

variable "owner" {
  description = "Owner tag"
  type        = string
}

variable "application" {
  description = "Application tag value"
  default     = "asdme-b2c"
}

variable "multi_az" {
  description = "Enable Multi-AZ for RDS"
  type        = bool
  default     = true
}

# --- Mandatory tags required by LZA tag policy ---

locals {
  common_tags = {
    Environment        = var.environment
    Application        = var.application
    Owner              = var.owner
    DataClassification = "PHI"
    CostCenter         = "Default"
    HIPAAScope         = "InScope"
  }
}
