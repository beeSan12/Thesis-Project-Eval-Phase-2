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
}

variable "network_name" {
  description = "Name of the OpenStack network to attach the instance to"
  type        = string
}

variable "subnet_name" {
  description = "Name of the OpenStack subnet for the instance"
  type        = string
}

variable "router_name" {
  description = "Name of the OpenStack router to connect the subnet to the external network"
  type        = string
}

variable "external_network_id" {
  description = "ID of the external network for floating IP allocation"
  type        = string
}

variable "floating_ip_pool" {
  description = "Name of the floating IP pool for external access"
  type        = string
}

variable "instance_name" {
  description = "Name for the virtual machine instance"
  type        = string
}

variable "security_group_name" {
  description = "Name for the security group"
  type        = string
}

variable "ssh_user" {
  description = "SSH username for the instance (depends on the image)"
  type        = string
}

variable "region" {
  description = "OpenStack region"
  type        = string
  default     = "RegionOne"
}

variable "availability_zone" {
  description = "Availability zone for the instance"
  type        = string
}