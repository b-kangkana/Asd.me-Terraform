terraform {
  required_version = ">= 1.5"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region  = var.aws_region
  profile = var.profile
}

# --- Look up existing LZA VPC and subnets ---

data "aws_caller_identity" "current" {}

data "aws_vpc" "workload" {
  filter {
    name   = "tag:Name"
    values = [var.vpc_name]
  }
}

data "aws_subnets" "app" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.workload.id]
  }
  filter {
    name   = "tag:Name"
    values = ["${var.subnet_prefix}-App-Subnet-*"]
  }
}

data "aws_subnets" "db" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.workload.id]
  }
  filter {
    name   = "tag:Name"
    values = ["${var.subnet_prefix}-DB-Subnet-*"]
  }
}

data "aws_subnets" "public" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.workload.id]
  }
  filter {
    name   = "tag:Name"
    values = ["${var.subnet_prefix}-Public-Subnet-*"]
  }
}
