variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "project_name" {
  description = "Project name prefix"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
}

variable "public_subnet_cidr" {
  description = "CIDR block for public subnet"
  type        = string
}

variable "private_subnet_cidr" {
  description = "CIDR block for private subnet"
  type        = string
}

variable "availability_zone" {
  description = "Availability zone for subnet and EBS volume"
  type        = string
}

variable "ami_id" {
  description = "AMI ID for all EC2 instances"
  type        = string
}

variable "instance_type" {
  description = "Instance type for all EC2 instances"
  type        = string
  default     = "t3.micro"
}

variable "key_name" {
  description = "SSH key pair name"
  type        = string
}

variable "allowed_ssh_cidr" {
  description = "CIDR allowed to SSH to instances"
  type        = string
}

variable "external_http_cidr" {
  description = "CIDR allowed to access load balancer on 8082"
  type        = string
}

variable "web_private_ips" {
  description = "Private IPs for web servers"
  type        = list(string)
}

variable "nfs_private_ip" {
  description = "Private IP for NFS server"
  type        = string
}

variable "lb_public_ip_association" {
  description = "Whether to associate a public IP to the load balancer"
  type        = bool
  default     = true
}

variable "web_public_ip_association" {
  description = "Whether to associate public IPs to web servers"
  type        = bool
  default     = false
}

variable "nfs_public_ip_association" {
  description = "Whether to associate public IP to NFS server"
  type        = bool
  default     = false
}

variable "nfs_volume_size" {
  description = "Size of EBS volume for NFS server in GiB"
  type        = number
  default     = 10
}

variable "nfs_device_name" {
  description = "Device name for attached EBS volume"
  type        = string
  default     = "/dev/sdf"
}

variable "common_tags" {
  description = "Common tags"
  type        = map(string)
  default     = {}
}