variable "auth_url" {
  description = "OpenStack Identity endpoint"
  type        = string
  sensitive   = true
}

variable "region" {
  description = "OpenStack region"
  type        = string
}

variable "tenant_name" {
  description = "OpenStack project/tenant name"
  type        = string
  sensitive   = true
}

variable "user_name" {
  description = "OpenStack username"
  type        = string
  sensitive   = true
}

variable "password" {
  description = "OpenStack password"
  type        = string
  sensitive   = true
}

variable "domain_name" {
  description = "OpenStack domain name"
  type        = string
  default     = "Default"
}

variable "external_network_name" {
  description = "External/public network name"
  type        = string
}

variable "internal_network_name" {
  description = "Existing internal network name"
  type        = string
}

variable "internal_subnet_cidr" {
  description = "CIDR of the internal network"
  type        = string
}

variable "image_name" {
  description = "Image name for instances"
  type        = string
}

variable "flavor_web" {
  description = "Flavor for web servers"
  type        = string
}

variable "flavor_lb" {
  description = "Flavor for load balancer"
  type        = string
}

variable "flavor_nfs" {
  description = "Flavor for NFS server"
  type        = string
}

variable "keypair_name" {
  description = "Existing OpenStack keypair name"
  type        = string
}

variable "ssh_allowed_cidr" {
  description = "CIDR allowed for SSH access"
  type        = string
}

variable "external_http_cidr" {
  description = "CIDR allowed to reach load balancer on 8082"
  type        = string
}

variable "web_instance_count" {
  description = "Number of web servers"
  type        = number
  default     = 2
}

variable "volume_size" {
  description = "NFS data volume size in GB"
  type        = number
  default     = 20
}

variable "instance_name_prefix" {
  description = "Prefix for instance names"
  type        = string
  default     = "app"
}

variable "ansible_user" {
  description = "SSH user used by Ansible"
  type        = string
  default     = "ubuntu"
}

variable "private_key_path" {
  description = "Path to SSH private key for Ansible"
  type        = string
}

variable "nfs_export_path" {
  description = "Exported path on NFS server"
  type        = string
  default     = "/srv/nfs/shared"
}

variable "nfs_mount_device" {
  description = "Device path of attached volume on the NFS server"
  type        = string
  default     = "/dev/vdb"
}

variable "web_mount_path" {
  description = "Path mounted on web servers"
  type        = string
  default     = "/usr/share/nginx/html"
}