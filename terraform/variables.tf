variable "openstack_auth_url" {
  description = "OpenStack authentication URL"
  type        = string
}

variable "openstack_region" {
  description = "OpenStack region"
  type        = string
  default     = "RegionOne"
}

variable "openstack_tenant_name" {
  description = "OpenStack tenant/project name"
  type        = string
}

variable "openstack_user_name" {
  description = "OpenStack username"
  type        = string
  sensitive   = true
}

variable "openstack_password" {
  description = "OpenStack password"
  type        = string
  sensitive   = true
}

variable "external_network_name" {
  description = "Name of the external/public network"
  type        = string
  default     = "external"
}

variable "image_name" {
  description = "Name of the OS image to use"
  type        = string
  default     = "Ubuntu-22.04"
}

variable "flavor_name" {
  description = "Name of the instance flavor"
  type        = string
  default     = "m1.small"
}

variable "keypair_name" {
  description = "Name of the SSH keypair to use"
  type        = string
}

variable "internal_network_cidr" {
  description = "CIDR block for the internal network"
  type        = string
  default     = "10.0.1.0/24"
}

variable "dns_nameservers" {
  description = "DNS nameservers for the subnet"
  type        = list(string)
  default     = ["8.8.8.8", "8.8.4.4"]
}

variable "webserver_port" {
  description = "Port on which web servers listen"
  type        = number
  default     = 80
}

variable "lb_port" {
  description = "Port on which the load balancer listens"
  type        = number
  default     = 8082
}