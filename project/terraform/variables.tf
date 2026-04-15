variable "auth_url" {
  description = "OpenStack authentication URL"
  type        = string
  sensitive   = true
}

variable "region" {
  description = "OpenStack region"
  type        = string
}

variable "project_name" {
  description = "OpenStack project/tenant name"
  type        = string
}

variable "username" {
  description = "OpenStack username"
  type        = string
  sensitive   = true
}

variable "password" {
  description = "OpenStack password"
  type        = string
  sensitive   = true
}

variable "user_domain_name" {
  description = "OpenStack user domain name"
  type        = string
  default     = "Default"
}

variable "instance_name" {
  description = "Name of the VM instance"
  type        = string
  default     = "web-01"
}

variable "image_name" {
  description = "OpenStack image name"
  type        = string
}

variable "flavor_name" {
  description = "OpenStack flavor name"
  type        = string
}

variable "network_name" {
  description = "OpenStack internal network name"
  type        = string
}

variable "subnet_name" {
  description = "OpenStack subnet name"
  type        = string
}

variable "router_name" {
  type    = string
  default = "router1"
}

variable "subnetwork_cidr" {
  type    = string
  default = "192.168.1.0/24"
}

variable "external_network_name" {
  description = "OpenStack external network name or floating IP pool"
  type        = string
}

variable "external_network_id" {
  description = "OpenStack external network ID (alternative to name)"
  type        = string
}

variable "ssh_key_name" {
  description = "Existing OpenStack SSH keypair name"
  type        = string
}

variable "private_key_path" {
  description = "Path to the SSH private key used by Ansible"
  type        = string
}

variable "ssh_user" {
  description = "SSH username for the instance image"
  type        = string
  default     = "ubuntu"
}

variable "security_group_name" {
  description = "Security group name for the web server"
  type        = string
  default     = "web-server-sg"
}

variable "ansible_inventory_file" {
  description = "Path to generated Ansible inventory file"
  type        = string
  default     = "../ansible/inventory.ini"
}