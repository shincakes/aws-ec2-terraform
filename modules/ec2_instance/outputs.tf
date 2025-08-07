output "id" {
  description = "The ID of the instance"
  value       = aws_instance.this.id
}

output "arn" {
  description = "The ARN of the instance"
  value       = aws_instance.this.arn
}

output "availability_zone" {
  description = "The availability zone of the created instance"
  value       = aws_instance.this.availability_zone
}

output "placement_group" {
  description = "The placement group of the created instance"
  value       = aws_instance.this.placement_group
}

output "primary_network_interface_id" {
  description = "The ID of the instance's primary network interface"
  value       = aws_instance.this.primary_network_interface_id
}

output "private_dns" {
  description = "The private DNS name assigned to the instance"
  value       = aws_instance.this.private_dns
}

output "private_ip" {
  description = "The private IP address assigned to the instance"
  value       = aws_instance.this.private_ip
}

output "public_dns" {
  description = "The public DNS name assigned to the instance"
  value       = aws_instance.this.public_dns
}

output "public_ip" {
  description = "The public IP address assigned to the instance"
  value       = aws_instance.this.public_ip
}

output "ipv6_addresses" {
  description = "The IPv6 address assigned to the instance"
  value       = aws_instance.this.ipv6_addresses
}

output "instance_state" {
  description = "The state of the instance"
  value       = aws_instance.this.instance_state
}

output "outpost_arn" {
  description = "The ARN of the Outpost the instance is assigned to"
  value       = aws_instance.this.outpost_arn
}

output "password_data" {
  description = "Base-64 encoded encrypted password data for the instance"
  value       = aws_instance.this.password_data
}

output "root_block_device" {
  description = "Root block device information"
  value = [
    for device in aws_instance.this.root_block_device : {
      delete_on_termination = device.delete_on_termination
      device_name           = device.device_name
      encrypted             = device.encrypted
      iops                  = device.iops
      kms_key_id            = device.kms_key_id
      volume_size           = device.volume_size
      volume_type           = device.volume_type
      throughput            = device.throughput
      tags                  = device.tags
    }
  ]
}

output "ebs_block_device" {
  description = "EBS block device information"
  value = [
    for device in aws_instance.this.ebs_block_device : {
      delete_on_termination = device.delete_on_termination
      device_name           = device.device_name
      encrypted             = device.encrypted
      iops                  = device.iops
      kms_key_id            = device.kms_key_id
      snapshot_id           = device.snapshot_id
      volume_size           = device.volume_size
      volume_type           = device.volume_type
      throughput            = device.throughput
      tags                  = device.tags
    }
  ]
}

output "ephemeral_block_device" {
  description = "Ephemeral block device information"
  value = [
    for device in aws_instance.this.ephemeral_block_device : {
      device_name  = device.device_name
      no_device    = device.no_device
      virtual_name = device.virtual_name
    }
  ]
}

output "ebs_volumes" {
  description = "Map of EBS volumes created and their attributes"
  value = {
    for k, v in aws_ebs_volume.this : k => {
      id                 = v.id
      arn                = v.arn
      availability_zone  = v.availability_zone
      size               = v.size
      type               = v.type
      iops               = v.iops
      throughput         = v.throughput
      encrypted          = v.encrypted
      kms_key_id         = v.kms_key_id
      snapshot_id        = v.snapshot_id
      tags               = v.tags
    }
  }
}

output "security_group_id" {
  description = "The ID of the security group"
  value       = var.create_security_group ? aws_security_group.this[0].id : null
}

output "security_group_arn" {
  description = "The ARN of the security group"
  value       = var.create_security_group ? aws_security_group.this[0].arn : null
}

output "security_group_name" {
  description = "The name of the security group"
  value       = var.create_security_group ? aws_security_group.this[0].name : null
}

output "iam_instance_profile_arn" {
  description = "ARN assigned by AWS to the instance profile"
  value       = var.create_iam_instance_profile ? aws_iam_instance_profile.this[0].arn : null
}

output "iam_instance_profile_id" {
  description = "Instance profile's ID"
  value       = var.create_iam_instance_profile ? aws_iam_instance_profile.this[0].id : null
}

output "iam_instance_profile_unique" {
  description = "Stable and unique string identifying the IAM instance profile"
  value       = var.create_iam_instance_profile ? aws_iam_instance_profile.this[0].unique_id : null
}

output "ami" {
  description = "AMI ID that was used to create the instance"
  value       = aws_instance.this.ami
}

output "capacity_reservation_specification" {
  description = "Capacity reservation specification of the instance"
  value       = aws_instance.this.capacity_reservation_specification
}

output "tags_all" {
  description = "A map of tags assigned to the resource, including those inherited from the provider default_tags configuration block"
  value       = aws_instance.this.tags_all
} 