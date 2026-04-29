variable "aws_region" {
  description = "AWS region for the lightweight lab infrastructure."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name used for tagging AWS resources."
  type        = string
  default     = "openshift-gitops-platform"
}

variable "environment" {
  description = "Environment tag for lab resources."
  type        = string
  default     = "demo"
}

variable "vpc_cidr" {
  description = "CIDR block for the demo VPC."
  type        = string
  default     = "10.20.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet placeholder."
  type        = string
  default     = "10.20.1.0/24"
}

variable "admin_cidr" {
  description = "Trusted CIDR allowed to SSH to the optional helper node."
  type        = string
  default     = "0.0.0.0/0"
}

variable "create_helper_node" {
  description = "Set to true only in a lab account to create an EC2 helper node."
  type        = bool
  default     = false
}

variable "helper_ami_id" {
  description = "AMI ID for the optional helper node. Replace with a valid AMI for your region."
  type        = string
  default     = "ami-xxxxxxxxxxxxxxxxx"
}

variable "helper_instance_type" {
  description = "Instance type for the optional helper node."
  type        = string
  default     = "t3.micro"
}
