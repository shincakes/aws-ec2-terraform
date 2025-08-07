variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "ap-southeast-1"
}

variable "aws_ami_id" {
  description = "AMI ID for EC2 instances (Amazon Linux 2)"
  type        = string
  default     = "ami-0df7a207adb9748c7" # Amazon Linux 2 in ap-southeast-1
}

variable "key_name" {
  description = "Name of the SSH key pair"
  type        = string
  default     = "terraform-key"
}

variable "vpc_id" {
  description = "VPC ID where instances will be launched"
  type        = string
  default     = "vpc-12345678" # Replace with your VPC ID
}

variable "subnet_id" {
  description = "Subnet ID where instances will be launched"
  type        = string
  default     = "subnet-12345678" # Replace with your subnet ID
}

variable "environment" {
  description = "Environment name for tagging"
  type        = string
  default     = "production"
}

variable "project" {
  description = "Project name for tagging"
  type        = string
  default     = "kubernetes-cluster"
} 