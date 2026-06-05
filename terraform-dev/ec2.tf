# --- EC2 Instance (LZA compliant) ---

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_launch_template" "backend" {
  name = "${var.project_name}-backend-lt"

  image_id      = data.aws_ami.amazon_linux.id
  instance_type = "t3.medium"

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_profile.name
  }

  network_interfaces {
    associate_public_ip_address = false
    security_groups             = [aws_security_group.ec2.id]
    subnet_id                   = data.aws_subnets.app.ids[0]
  }

  metadata_options {
    http_tokens                 = "required"
    http_endpoint               = "enabled"
    http_put_response_hop_limit = 2
  }

  block_device_mappings {
    device_name = "/dev/xvda"
    ebs {
      volume_size = 30
      volume_type = "gp3"
      encrypted   = true
    }
  }

  user_data = "IyEvYmluL2Jhc2gKZG5mIHVwZGF0ZSAteQpkbmYgaW5zdGFsbCAteSBkb2NrZXIKc3lzdGVtY3RsIGVuYWJsZSAtLW5vdyBkb2NrZXIKdXNlcm1vZCAtYUcgZG9ja2VyIGVjMi11c2VyCg=="

  tag_specifications {
    resource_type = "instance"
    tags = merge(local.common_tags, { Name = "${var.project_name}-backend" })
  }

  tag_specifications {
    resource_type = "volume"
    tags = merge(local.common_tags, { Name = "${var.project_name}-backend-vol" })
  }

  tag_specifications {
    resource_type = "network-interface"
    tags = merge(local.common_tags, { Name = "${var.project_name}-backend-eni" })
  }

  tags = local.common_tags
}

resource "aws_instance" "backend" {
  launch_template {
    id      = aws_launch_template.backend.id
    version = "$Latest"
  }

  lifecycle {
    ignore_changes = [user_data]
  }

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-backend"
  })

  volume_tags= local.common_tags
}
