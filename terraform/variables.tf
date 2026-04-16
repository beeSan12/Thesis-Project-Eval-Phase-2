variable "ssh_key_name" {
  description = "Name of the SSH keypair registered in OpenStack"
  type        = string
}

variable "private_key_path" {
  description = "Local path to the SSH private key (identity file)"
  type        = string
}

variable "image_name" {
  description = "Name of the OS image to use for the instance"
  type        = string
  default     = "Ubuntu 22.04"
}

variable "flavor_name" {
  description = "Name of the compute flavor for the instance"
  type        = string
  default     = "m1.small"
}

variable "network_name" {
  description = "Name of the OpenStack network to attach the instance to"
  type        = string
  default     = "private"
}

variable "floating_ip_pool" {
  description = "Name of the floating IP pool for external access"
  type        = string
  default     = "public"
}

variable "instance_name" {
  description = "Name for the virtual machine instance"
  type        = string
  default     = "web-server"
}

variable "security_group_name" {
  description = "Name for the security group"
  type        = string
  default     = "web-server-sg"
}

variable "ssh_user" {
  description = "SSH username for the instance (depends on the image)"
  type        = string
  default     = "ubuntu"
}

variable "region" {
  description = "OpenStack region"
  type        = string
  default     = "RegionOne"
}

variable "availability_zone" {
  description = "Availability zone for the instance"
  type        = string
  default     = "nova"
}