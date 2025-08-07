#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to load environment file
load_env_file() {
    local env_file=".env"
    
    if [ -f "$env_file" ]; then
        print_status "Loading environment file: $env_file"
        
        # Source the environment file
        set -a  # automatically export all variables
        source "$env_file"
        set +a  # stop automatically exporting
        
        print_success "Environment file loaded successfully"
        return 0
    else
        print_warning "Environment file $env_file not found"
        return 1
    fi
}

# Function to create environment file template
create_env_template() {
    local env_file=".env"
    
    print_status "Creating environment file template: $env_file"
    
    cat > "$env_file" << EOF
# AWS Credentials
AWS_ACCESS_KEY_ID=your_access_key_here
AWS_SECRET_ACCESS_KEY=your_secret_key_here
AWS_REGION=ap-southeast-1

# Terraform Configuration
TF_VAR_vpc_id=vpc-your-vpc-id
TF_VAR_subnet_id=subnet-your-subnet-id
TF_VAR_key_name=terraform-key

# Auto-deploy settings (set to true for fully automated deployment)
AUTO_DEPLOY=true
EOF

    print_success "Environment file template created: $env_file"
    print_warning "Please update $env_file with your actual values before running the script again"
}

# Function to check AWS credentials
check_aws_credentials() {
    print_status "Checking AWS credentials..."
    
    if [ -n "$AWS_ACCESS_KEY_ID" ] && [ -n "$AWS_SECRET_ACCESS_KEY" ]; then
        # Export credentials to environment
        export AWS_ACCESS_KEY_ID
        export AWS_SECRET_ACCESS_KEY
        export AWS_REGION
        
        # Test credentials
        if aws sts get-caller-identity >/dev/null 2>&1; then
            print_success "AWS credentials are valid"
            aws sts get-caller-identity
            return 0
        else
            print_error "AWS credentials are invalid"
            return 1
        fi
    else
        print_warning "AWS credentials not found in environment"
        return 1
    fi
}

# Function to create SSH key pair if it doesn't exist
create_ssh_key_pair() {
    local key_name=${TF_VAR_key_name:-terraform-key}
    
    print_status "Checking if SSH key pair '$key_name' exists..."
    
    if aws ec2 describe-key-pairs --key-names "$key_name" >/dev/null 2>&1; then
        print_success "SSH key pair '$key_name' already exists"
        return 0
    else
        print_status "Creating SSH key pair '$key_name'..."
        
        # Create the key pair
        if aws ec2 create-key-pair \
            --key-name "$key_name" \
            --query 'KeyMaterial' \
            --output text > "${key_name}.pem"; then
            
            # Set proper permissions
            chmod 400 "${key_name}.pem"
            
            print_success "SSH key pair '$key_name' created successfully"
            print_warning "Private key saved to: ${key_name}.pem"
            print_warning "Keep this file secure and never commit it to version control"
            return 0
        else
            print_error "Failed to create SSH key pair '$key_name'"
            return 1
        fi
    fi
}

# Function to validate required tools
validate_requirements() {
    print_status "Validating requirements..."
    
    local missing_tools=()
    
    if ! command_exists terraform; then
        missing_tools+=("terraform")
    fi
    
    if ! command_exists aws; then
        missing_tools+=("aws-cli")
    fi
    
    if [ ${#missing_tools[@]} -ne 0 ]; then
        print_error "Missing required tools: ${missing_tools[*]}"
        print_status "Please install the missing tools and try again"
        exit 1
    fi
    
    print_success "All required tools are available"
}

# Function to update terraform.tfvars from environment variables
update_tfvars_from_env() {
    print_status "Updating terraform.tfvars from environment variables..."
    
    # Use environment variables if available, otherwise use defaults
    local user_region=${AWS_REGION:-ap-southeast-1}
    local user_vpc_id=${TF_VAR_vpc_id:-vpc-12345678}
    local user_subnet_id=${TF_VAR_subnet_id:-subnet-12345678}
    local user_key_name=${TF_VAR_key_name:-terraform-key}
    
    # Update terraform.tfvars
    sed -i.bak "s/aws_region = \".*\"/aws_region = \"$user_region\"/" terraform.tfvars
    sed -i.bak "s/vpc_id    = \".*\"/vpc_id    = \"$user_vpc_id\"/" terraform.tfvars
    sed -i.bak "s/subnet_id = \".*\"/subnet_id = \"$user_subnet_id\"/" terraform.tfvars
    sed -i.bak "s/key_name = \".*\"/key_name = \"$user_key_name\"/" terraform.tfvars
    
    print_success "terraform.tfvars updated from environment variables"
}

# Function to run Terraform
run_terraform() {
    print_status "Initializing Terraform..."
    if ! terraform init; then
        print_error "Terraform initialization failed"
        exit 1
    fi
    
    print_status "Validating Terraform configuration..."
    if ! terraform validate; then
        print_error "Terraform validation failed"
        exit 1
    fi
    
    print_status "Planning Terraform deployment..."
    if ! terraform plan -out=tfplan; then
        print_error "Terraform plan failed"
        exit 1
    fi
    
    # Check if auto-deploy is enabled
    if [ "$AUTO_DEPLOY" = "true" ]; then
        print_status "Auto-deploy enabled. Applying Terraform configuration..."
        if ! terraform apply tfplan; then
            print_error "Terraform apply failed"
            exit 1
        fi
        print_success "Terraform deployment completed successfully!"
    else
        print_warning "Review the plan above. Do you want to apply? (y/N): "
        read -r response
        if [[ "$response" =~ ^[Yy]$ ]]; then
            print_status "Applying Terraform configuration..."
            if ! terraform apply tfplan; then
                print_error "Terraform apply failed"
                exit 1
            fi
            print_success "Terraform deployment completed successfully!"
        else
            print_warning "Deployment cancelled by user"
            exit 0
        fi
    fi
}

# Function to display instance information
display_instances() {
    print_status "Retrieving instance information..."
    
    echo
    echo "=== EC2 Instance Information ==="
    echo
    
    # Get outputs
    terraform output -json | jq -r '
        .all_instances.value | to_entries[] | 
        "Instance: \(.key)" +
        "\n  ID: \(.value.id)" +
        "\n  Public IP: \(.value.public_ip)" +
        "\n  Private IP: \(.value.private_ip)" +
        "\n  Role: \(.value.role)" +
        "\n"
    ' 2>/dev/null || {
        print_warning "Could not parse instance information. Showing raw output:"
        terraform output
    }
}

# Function to display SSH connection information
display_ssh_info() {
    local key_name=${TF_VAR_key_name:-terraform-key}
    
    echo
    echo "=== SSH Connection Information ==="
    echo "SSH Key: ${key_name}.pem"
    echo "SSH Command Example:"
    echo "  ssh -i ${key_name}.pem ec2-user@<PUBLIC_IP>"
    echo
    print_warning "Make sure to use the correct username for your AMI:"
    echo "  - Amazon Linux 2: ec2-user"
    echo "  - Ubuntu: ubuntu"
    echo "  - RHEL/CentOS: ec2-user"
    echo
}

# Main execution
main() {
    echo "=========================================="
    echo "    AWS EC2 Instance Provisioning Script"
    echo "=========================================="
    echo
    
    # Validate requirements
    validate_requirements
    
    # Try to load environment file
    if ! load_env_file; then
        print_warning "No environment file found. Creating template..."
        create_env_template
        print_error "Please update the .env file with your credentials and run the script again"
        exit 1
    fi
    
    # Check AWS credentials
    if ! check_aws_credentials; then
        print_error "Invalid credentials in .env file. Please check your configuration."
        exit 1
    fi
    
    # Create SSH key pair if it doesn't exist
    if ! create_ssh_key_pair; then
        print_error "Failed to create SSH key pair. Please check your AWS permissions."
        exit 1
    fi
    
    # Update configuration from environment variables
    if [ -n "$TF_VAR_vpc_id" ] && [ -n "$TF_VAR_subnet_id" ] && [ -n "$TF_VAR_key_name" ]; then
        update_tfvars_from_env
    else
        print_error "Missing required configuration variables in .env file"
        print_status "Please ensure TF_VAR_vpc_id, TF_VAR_subnet_id, and TF_VAR_key_name are set"
        exit 1
    fi
    
    # Run Terraform
    run_terraform
    
    # Display results
    display_instances
    display_ssh_info
    
    print_success "Setup completed successfully!"
    echo
    print_status "Next steps:"
    echo "1. SSH into your instances using the public IPs above"
    echo "2. Use the SSH key file: ${TF_VAR_key_name:-terraform-key}.pem"
    echo "3. Configure your Kubernetes cluster"
    echo
}

# Run main function
main "$@"