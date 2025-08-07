# AWS EC2 Instance Provisioning with Terraform

This project provides a modular Terraform configuration to provision four EC2 instances in AWS for a Kubernetes cluster setup. The configuration follows the best practices and patterns from the [terraform-aws-modules/terraform-aws-ec2-instance](https://github.com/terraform-aws-modules/terraform-aws-ec2-instance) repository.

## 🏗️ Architecture

The configuration provisions the following EC2 instances:

| Name | Description | CPU | RAM | Storage | Instance Type |
|------|-------------|-----|-----|---------|---------------|
| `jumpbox` | Administration host | 1 | 512MB | 10GB | `t3.nano` |
| `server` | Kubernetes server | 1 | 2GB | 20GB | `t3.small` |
| `node-0` | Kubernetes worker node | 1 | 2GB | 20GB | `t3.small` |
| `node-1` | Kubernetes worker node | 1 | 2GB | 20GB | `t3.small` |

## 📁 Project Structure

```
aws-terraform/
├── modules/
│   └── ec2_instance/
│       ├── main.tf          # EC2 instance and security group resources
│       ├── variables.tf     # Input variables for the module
│       ├── outputs.tf       # Output values from the module
│       └── versions.tf      # Terraform and provider version requirements
├── main.tf                  # Main Terraform configuration
├── variables.tf             # Root level variables
├── outputs.tf               # Root level outputs
├── provider.tf              # AWS provider configuration
├── terraform.tfvars         # Variable values (customize this)
├── setup.sh                 # Automated deployment script
└── README.md                # This file
```

## 🚀 Enhanced Features

This configuration includes several enhancements based on the terraform-aws-modules patterns:

### **🔧 Advanced Module Features**
- **Dynamic AMI Selection**: Automatic AMI discovery with configurable filters
- **Flexible Security Groups**: Dynamic ingress/egress rules with comprehensive options
- **IAM Integration**: Optional IAM instance profiles and roles
- **Advanced Storage**: Support for multiple EBS volumes, ephemeral storage, and volume attachments
- **Metadata Options**: Configurable instance metadata service settings
- **CPU Options**: Customizable CPU core count and threading
- **Capacity Reservations**: Support for capacity reservation specifications
- **Comprehensive Outputs**: Detailed instance and resource information

### **🛡️ Security Enhancements**
- **Encrypted Storage**: All EBS volumes encrypted by default
- **IMDSv2 Support**: Configurable metadata service security
- **Flexible Security Groups**: Granular control over network access
- **IAM Best Practices**: Optional instance profiles with least privilege

### **⚡ Performance Optimizations**
- **GP3 Volumes**: Modern EBS volume type with better performance
- **Monitoring**: Optional detailed monitoring
- **Placement Groups**: Support for high-performance networking
- **Tenancy Options**: Dedicated host and instance tenancy support

## 🛠️ Prerequisites

Before running this configuration, ensure you have:

1. **Terraform** (version >= 1.0) installed
2. **AWS CLI** installed and configured
3. **AWS Account** with appropriate permissions
4. **SSH Key Pair** created in AWS
5. **VPC and Subnet** IDs where instances will be launched

## 🚀 Quick Start

### Option 1: Automated Setup (Recommended)

1. **Clone or download this repository**
   ```bash
   git clone <repository-url>
   cd aws-terraform
   ```

2. **Run the setup script**
   ```bash
   ./setup.sh
   ```

   The script will:
   - Validate requirements
   - Check AWS credentials
   - Prompt for configuration values
   - Initialize and apply Terraform
   - Display instance information

### Option 2: Manual Setup

1. **Configure variables**
   Edit `terraform.tfvars` with your values:
   ```hcl
   aws_region = "ap-southeast-1"
   vpc_id     = "vpc-your-vpc-id"
   subnet_id  = "subnet-your-subnet-id"
   key_name   = "your-ssh-key-name"
   ```

2. **Initialize Terraform**
   ```bash
   terraform init
   ```

3. **Plan the deployment**
   ```bash
   terraform plan
   ```

4. **Apply the configuration**
   ```bash
   terraform apply
   ```

## ⚙️ Configuration

### Instance Types

The configuration uses AWS Free Tier-compatible instance types:

- **t3.nano**: 1 vCPU, 512MB RAM (for jumpbox)
- **t3.small**: 1 vCPU, 2GB RAM (for server and worker nodes)

### Storage Configuration

- **Jumpbox**: 10GB GP3 encrypted EBS volume
- **Server & Worker Nodes**: 20GB GP3 encrypted EBS volumes

### Security Groups

Each instance gets its own security group with:
- SSH access (port 22) from anywhere
- All outbound traffic allowed

## 🔧 Advanced Customization

### Using the Enhanced Module Features

The enhanced module supports many advanced features:

#### **Dynamic AMI Selection**
```hcl
module "example" {
  source = "./modules/ec2_instance"
  
  # Let the module find the latest Amazon Linux 2 AMI
  ami_id = null  # Will use data source
  ami_owners = ["amazon"]
  ami_filter = [
    {
      name   = "name"
      values = ["amzn2-ami-hvm-*-x86_64-gp2"]
    }
  ]
}
```

#### **Advanced Security Groups**
```hcl
module "example" {
  source = "./modules/ec2_instance"
  
  security_group_ingress_rules = [
    {
      description = "SSH access"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = ["10.0.0.0/8"]
    },
    {
      description = "HTTP access"
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  ]
}
```

#### **Multiple EBS Volumes**
```hcl
module "example" {
  source = "./modules/ec2_instance"
  
  ebs_volumes = {
    data = {
      device_name = "/dev/sdf"
      size        = 100
      type        = "gp3"
      encrypted   = true
    },
    logs = {
      device_name = "/dev/sdg"
      size        = 50
      type        = "gp3"
      encrypted   = true
    }
  }
}
```

#### **IAM Instance Profile**
```hcl
module "example" {
  source = "./modules/ec2_instance"
  
  create_iam_instance_profile = true
  iam_role_name              = "my-ec2-role"
}
```

### Modifying Instance Types

To change instance types, edit the `instance_type` parameter in `main.tf`:

```hcl
module "jumpbox" {
  # ... other configuration
  instance_type = "t3.micro"  # Change from t3.nano
  # ... rest of configuration
}
```

### Adding Additional Instances

To add more instances, copy an existing module block in `main.tf`:

```hcl
module "additional_node" {
  source = "./modules/ec2_instance"

  name         = "node-2"
  role         = "kubernetes-worker"
  ami_id       = var.aws_ami_id
  instance_type = "t3.small"
  key_name     = var.key_name
  subnet_id    = var.subnet_id
  vpc_id       = var.vpc_id
  associate_public_ip_address = true
  
  root_block_device = [
    {
      volume_size = 20
      volume_type = "gp3"
      encrypted   = true
    }
  ]
  
  tags = local.common_tags
}
```

### Custom User Data

Modify the `user_data` parameter in each module to install additional software:

```hcl
user_data = <<-EOF
#!/bin/bash
yum update -y
yum install -y docker git vim wget curl
systemctl start docker
systemctl enable docker
# Add your custom commands here
EOF
```

## 📊 Outputs

After successful deployment, Terraform will output:

- Instance IDs and ARNs
- Public and private IP addresses
- Security group information
- EBS volume details
- Summary of all instances

Example output:
```
jumpbox_public_ip = "3.250.123.45"
kubernetes_server_public_ip = "3.250.123.46"
kubernetes_node_0_public_ip = "3.250.123.47"
kubernetes_node_1_public_ip = "3.250.123.48"
```

## 🔐 Security Considerations

1. **SSH Key Management**: Ensure your SSH private key is secure
2. **Security Groups**: Review and restrict security group rules as needed
3. **IAM Permissions**: Use least privilege principle for AWS credentials
4. **Encryption**: All EBS volumes are encrypted by default
5. **Metadata Service**: Consider using IMDSv2 for enhanced security
6. **Network Security**: Use private subnets and bastion hosts in production

## 🧹 Cleanup

To destroy all resources:

```bash
terraform destroy
```

⚠️ **Warning**: This will permanently delete all created resources.

## 📝 Notes

- **AMI ID**: The default AMI ID is for Amazon Linux 2 in ap-southeast-1. Update it for different regions
- **Free Tier**: t3.nano and t3.small are eligible for AWS Free Tier
- **Costs**: Monitor your AWS costs, especially after Free Tier period
- **Networking**: Ensure your VPC/subnet has internet connectivity for the instances
- **Module Compatibility**: This module follows terraform-aws-modules patterns for consistency

## 🤝 Contributing

Feel free to submit issues and enhancement requests!

## 📄 License

This project is open source and available under the [MIT License](LICENSE). 