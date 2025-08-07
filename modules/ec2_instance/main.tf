locals {
  # Use provided name or generate one
  name = var.name != null ? var.name : var.name_prefix

  # Common tags
  common_tags = merge(var.tags, {
    Name = local.name
    Role = var.role
  })
}

# Data source for AMI if not provided
data "aws_ami" "this" {
  count = var.ami_id == null ? 1 : 0

  most_recent = true
  owners      = var.ami_owners

  dynamic "filter" {
    for_each = var.ami_filter
    content {
      name   = filter.value.name
      values = filter.value.values
    }
  }
}

# IAM instance profile (optional)
resource "aws_iam_instance_profile" "this" {
  count = var.create_iam_instance_profile ? 1 : 0

  name = "${local.name}-instance-profile"
  role = var.iam_role_name
}

# Security group
resource "aws_security_group" "this" {
  count = var.create_security_group ? 1 : 0

  name_prefix = "${local.name}-sg-"
  description = "Security group for ${local.name}"
  vpc_id      = var.vpc_id

  dynamic "ingress" {
    for_each = var.security_group_ingress_rules
    content {
      description      = ingress.value.description
      from_port        = ingress.value.from_port
      to_port          = ingress.value.to_port
      protocol         = ingress.value.protocol
      cidr_blocks      = lookup(ingress.value, "cidr_blocks", null)
      security_groups  = lookup(ingress.value, "security_groups", null)
      self             = lookup(ingress.value, "self", null)
    }
  }

  dynamic "egress" {
    for_each = var.security_group_egress_rules
    content {
      description      = egress.value.description
      from_port        = egress.value.from_port
      to_port          = egress.value.to_port
      protocol         = egress.value.protocol
      cidr_blocks      = lookup(egress.value, "cidr_blocks", null)
      security_groups  = lookup(egress.value, "security_groups", null)
      self             = lookup(egress.value, "self", null)
    }
  }

  tags = merge(local.common_tags, {
    Name = "${local.name}-security-group"
  })

  lifecycle {
    create_before_destroy = true
  }
}

# EC2 Instance
resource "aws_instance" "this" {
  ami           = var.ami_id != null ? var.ami_id : data.aws_ami.this[0].id
  instance_type = var.instance_type
  key_name      = var.key_name

  # Network configuration
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = var.create_security_group ? [aws_security_group.this[0].id] : var.vpc_security_group_ids
  associate_public_ip_address = var.associate_public_ip_address
  private_ip                  = var.private_ip

  # IAM configuration
  iam_instance_profile = var.create_iam_instance_profile ? aws_iam_instance_profile.this[0].name : var.iam_instance_profile

  # Monitoring
  monitoring = var.monitoring

  # User data
  user_data                   = var.user_data
  user_data_base64           = var.user_data_base64
  user_data_replace_on_change = var.user_data_replace_on_change

  # Root block device
  dynamic "root_block_device" {
    for_each = var.root_block_device
    content {
      delete_on_termination = lookup(root_block_device.value, "delete_on_termination", null)
      encrypted             = lookup(root_block_device.value, "encrypted", null)
      iops                  = lookup(root_block_device.value, "iops", null)
      kms_key_id            = lookup(root_block_device.value, "kms_key_id", null)
      volume_size           = lookup(root_block_device.value, "volume_size", null)
      volume_type           = lookup(root_block_device.value, "volume_type", null)
      throughput            = lookup(root_block_device.value, "throughput", null)
      tags                  = lookup(root_block_device.value, "tags", null)
    }
  }

  # EBS block devices
  dynamic "ebs_block_device" {
    for_each = var.ebs_block_device
    content {
      delete_on_termination = lookup(ebs_block_device.value, "delete_on_termination", null)
      device_name           = ebs_block_device.value.device_name
      encrypted             = lookup(ebs_block_device.value, "encrypted", null)
      iops                  = lookup(ebs_block_device.value, "iops", null)
      kms_key_id            = lookup(ebs_block_device.value, "kms_key_id", null)
      snapshot_id           = lookup(ebs_block_device.value, "snapshot_id", null)
      volume_size           = lookup(ebs_block_device.value, "volume_size", null)
      volume_type           = lookup(ebs_block_device.value, "volume_type", null)
      throughput            = lookup(ebs_block_device.value, "throughput", null)
      tags                  = lookup(ebs_block_device.value, "tags", null)
    }
  }

  # Ephemeral block devices
  dynamic "ephemeral_block_device" {
    for_each = var.ephemeral_block_device
    content {
      device_name  = ephemeral_block_device.value.device_name
      no_device    = lookup(ephemeral_block_device.value, "no_device", null)
      virtual_name = lookup(ephemeral_block_device.value, "virtual_name", null)
    }
  }

  # Metadata options
  metadata_options {
    http_endpoint               = var.metadata_http_endpoint
    http_tokens                 = var.metadata_http_tokens
    http_put_response_hop_limit = var.metadata_http_put_response_hop_limit
    instance_metadata_tags      = var.metadata_instance_metadata_tags
  }

  # CPU options
  dynamic "cpu_options" {
    for_each = var.cpu_options
    content {
      core_count       = cpu_options.value.core_count
      threads_per_core = cpu_options.value.threads_per_core
    }
  }

  # Capacity reservation
  dynamic "capacity_reservation_specification" {
    for_each = var.capacity_reservation_specification
    content {
      capacity_reservation_preference = lookup(capacity_reservation_specification.value, "capacity_reservation_preference", null)
      dynamic "capacity_reservation_target" {
        for_each = lookup(capacity_reservation_specification.value, "capacity_reservation_target", [])
        content {
          capacity_reservation_id = lookup(capacity_reservation_target.value, "capacity_reservation_id", null)
        }
      }
    }
  }

  # Credit specification
  dynamic "credit_specification" {
    for_each = var.credit_specification
    content {
      cpu_credits = credit_specification.value.cpu_credits
    }
  }

  # Enclave options
  dynamic "enclave_options" {
    for_each = var.enclave_options
    content {
      enabled = enclave_options.value.enabled
    }
  }

  # Hibernation
  hibernation = var.hibernation

  # Host ID
  host_id = var.host_id

  # Placement group
  placement_group = var.placement_group

  # Tenancy
  tenancy = var.tenancy

  # Tags
  tags = local.common_tags

  # Timeouts
  timeouts {
    create = var.timeouts.create
    update = var.timeouts.update
    delete = var.timeouts.delete
  }

  lifecycle {
    ignore_changes = [
      ami,
      user_data,
      user_data_base64,
    ]
  }
}

# EBS volumes (separate resources for better management)
resource "aws_ebs_volume" "this" {
  for_each = var.ebs_volumes

  availability_zone = aws_instance.this.availability_zone
  encrypted         = lookup(each.value, "encrypted", null)
  iops              = lookup(each.value, "iops", null)
  kms_key_id        = lookup(each.value, "kms_key_id", null)
  size              = lookup(each.value, "size", null)
  snapshot_id       = lookup(each.value, "snapshot_id", null)
  type              = lookup(each.value, "type", null)
  throughput        = lookup(each.value, "throughput", null)

  tags = merge(local.common_tags, {
    Name = "${local.name}-${each.key}"
  }, lookup(each.value, "tags", {}))
}

# EBS volume attachments
resource "aws_volume_attachment" "this" {
  for_each = var.ebs_volumes

  device_name = each.value.device_name
  volume_id   = aws_ebs_volume.this[each.key].id
  instance_id = aws_instance.this.id

  stop_instance_before_detaching = lookup(each.value, "stop_instance_before_detaching", true)
} 