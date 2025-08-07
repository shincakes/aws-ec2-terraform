variable "name" {
  description = "Name to be used on EC2 instance created"
  type        = string
  default     = null
}

variable "name_prefix" {
  description = "Creates a unique name beginning with the specified prefix"
  type        = string
  default     = null
}

variable "role" {
  description = "Role of the EC2 instance"
  type        = string
}

variable "ami_id" {
  description = "ID of AMI to use for the instance"
  type        = string
  default     = null
}

variable "ami_owners" {
  description = "List of AMI owners to limit search"
  type        = list(string)
  default     = ["amazon"]
}

variable "ami_filter" {
  description = "List of maps for AMI filter"
  type = list(object({
    name   = string
    values = list(string)
  }))
  default = [
    {
      name   = "name"
      values = ["amzn2-ami-hvm-*-x86_64-gp2"]
    }
  ]
}

variable "instance_type" {
  description = "The type of instance to start"
  type        = string
}

variable "key_name" {
  description = "Key name of the Key Pair to use for the instance"
  type        = string
  default     = null
}

variable "subnet_id" {
  description = "The VPC Subnet ID to launch in"
  type        = string
}

variable "vpc_id" {
  description = "The VPC ID"
  type        = string
}

variable "vpc_security_group_ids" {
  description = "A list of security group IDs to associate with"
  type        = list(string)
  default     = []
}

variable "associate_public_ip_address" {
  description = "If true, the EC2 instance will have associated public IP address"
  type        = bool
  default     = false
}

variable "private_ip" {
  description = "Private IP address to associate with the instance in a VPC"
  type        = string
  default     = null
}

variable "create_iam_instance_profile" {
  description = "Determines whether an IAM instance profile is created or to use an existing IAM instance profile"
  type        = bool
  default     = false
}

variable "iam_role_name" {
  description = "Name of IAM role to associate with the instance"
  type        = string
  default     = null
}

variable "iam_instance_profile" {
  description = "The IAM Instance Profile to launch the instance with"
  type        = string
  default     = null
}

variable "monitoring" {
  description = "If true, the launched EC2 instance will have detailed monitoring enabled"
  type        = bool
  default     = false
}

variable "user_data" {
  description = "The user data to provide when launching the instance"
  type        = string
  default     = null
}

variable "user_data_base64" {
  description = "Can be used instead of user_data to pass base64-encoded binary data directly"
  type        = string
  default     = null
}

variable "user_data_replace_on_change" {
  description = "When used in combination with user_data or user_data_base64 will trigger a destroy and recreate when set to true"
  type        = bool
  default     = false
}

variable "create_security_group" {
  description = "Determines whether a security group is created or to use an existing security group"
  type        = bool
  default     = true
}

variable "security_group_ingress_rules" {
  description = "List of ingress rules to create by name"
  type = list(object({
    description     = string
    from_port       = number
    to_port         = number
    protocol        = string
    cidr_blocks     = optional(list(string))
    security_groups = optional(list(string))
    self            = optional(bool)
  }))
  default = [
    {
      description = "SSH access"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  ]
}

variable "security_group_egress_rules" {
  description = "List of egress rules to create by name"
  type = list(object({
    description     = string
    from_port       = number
    to_port         = number
    protocol        = string
    cidr_blocks     = optional(list(string))
    security_groups = optional(list(string))
    self            = optional(bool)
  }))
  default = [
    {
      description = "All outbound traffic"
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = ["0.0.0.0/0"]
    }
  ]
}

variable "root_block_device" {
  description = "Customize details about the root block device of the instance"
  type = list(object({
    delete_on_termination = optional(bool)
    encrypted             = optional(bool)
    iops                  = optional(number)
    kms_key_id            = optional(string)
    volume_size           = optional(number)
    volume_type           = optional(string)
    throughput            = optional(number)
    tags                  = optional(map(string))
  }))
  default = [
    {
      volume_size = 8
      volume_type = "gp3"
      encrypted   = true
    }
  ]
}

variable "ebs_block_device" {
  description = "Additional EBS block devices to attach to the instance"
  type = list(object({
    delete_on_termination = optional(bool)
    device_name           = string
    encrypted             = optional(bool)
    iops                  = optional(number)
    kms_key_id            = optional(string)
    snapshot_id           = optional(string)
    volume_size           = optional(number)
    volume_type           = optional(string)
    throughput            = optional(number)
    tags                  = optional(map(string))
  }))
  default = []
}

variable "ephemeral_block_device" {
  description = "Customize Ephemeral (also known as Instance Store) volumes on the instance"
  type = list(object({
    device_name  = string
    no_device    = optional(bool)
    virtual_name = optional(string)
  }))
  default = []
}

variable "ebs_volumes" {
  description = "Map of EBS volumes to create and attach to the instance"
  type = map(object({
    device_name                    = string
    size                           = optional(number)
    type                           = optional(string)
    iops                           = optional(number)
    throughput                     = optional(number)
    encrypted                      = optional(bool)
    kms_key_id                     = optional(string)
    snapshot_id                    = optional(string)
    stop_instance_before_detaching = optional(bool)
    tags                           = optional(map(string))
  }))
  default = {}
}

variable "metadata_http_endpoint" {
  description = "If the metadata service is available"
  type        = string
  default     = "enabled"
}

variable "metadata_http_tokens" {
  description = "If session tokens are required for the metadata service"
  type        = string
  default     = "optional"
}

variable "metadata_http_put_response_hop_limit" {
  description = "The desired HTTP PUT response hop limit for instance metadata requests"
  type        = number
  default     = 2
}

variable "metadata_instance_metadata_tags" {
  description = "If access to instance tags from the instance metadata is enabled"
  type        = string
  default     = "disabled"
}

variable "cpu_options" {
  description = "CPU options for the instance"
  type = list(object({
    core_count       = number
    threads_per_core = number
  }))
  default = []
}

variable "capacity_reservation_specification" {
  description = "Describes an instance's Capacity Reservation targeting option"
  type = list(object({
    capacity_reservation_preference = optional(string)
    capacity_reservation_target = optional(list(object({
      capacity_reservation_id = optional(string)
    })))
  }))
  default = []
}

variable "credit_specification" {
  description = "Customize the credit specification of the instance"
  type = list(object({
    cpu_credits = string
  }))
  default = []
}

variable "enclave_options" {
  description = "Enable Nitro Enclaves on launched instances"
  type = list(object({
    enabled = bool
  }))
  default = []
}

variable "hibernation" {
  description = "If true, the launched EC2 instance will support hibernation"
  type        = bool
  default     = false
}

variable "host_id" {
  description = "ID of a dedicated host that the instance will be assigned to"
  type        = string
  default     = null
}

variable "placement_group" {
  description = "The Placement Group to start the instance in"
  type        = string
  default     = null
}

variable "tenancy" {
  description = "The tenancy of the instance (if the instance is running in a VPC)"
  type        = string
  default     = "default"
}

variable "timeouts" {
  description = "Define maximum timeout for creating, updating, and deleting EC2 instance resources"
  type = object({
    create = optional(string, "10m")
    update = optional(string, "10m")
    delete = optional(string, "20m")
  })
  default = {}
}

variable "tags" {
  description = "A mapping of tags to assign to the resource"
  type        = map(string)
  default     = {}
} 