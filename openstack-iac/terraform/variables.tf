# -----------------------------------------------------------------------------
# variables.tf - Input variables for OpenStack web server infrastructure
# -----------------------------------------------------------------------------

variable "openstack_auth_url" {
  description = "OpenStack Keystone authentication URL"
  type        = string
}

variable "openstack_region" {
  description = "OpenStack region name"
  type        = string
  default     = "RegionOne"
}

variable "openstack_tenant_name" {
  description = "OpenStack project/tenant name"
  type        = string
}

# Credentials sourced from environment variables (OS_USERNAME, OS_PASSWORD)
# Never hardcoded — Terraform reads them via the provider block.

variable "image_name" {
  description = "Name of the OS image to use for instances"
  type        = string
  default     = "Ubuntu-22.04"
}

variable "flavor_name" {
  description = "Instance flavor (size)"
  type        = string
  default     = "m1.small"
}

variable "network_name" {
  description = "Name of the OpenStack network to attach instances to"
  type        = string
  default     = "default"
}

variable "keypair_name" {
  description = "Name of the SSH keypair already registered in OpenStack"
  type        = string
}

variable "ssh_user" {
  description = "SSH username for the provisioned instances"
  type        = string
  default     = "ubuntu"
}

variable "ssh_private_key_path" {
  description = "Local path to the SSH private key for Ansible access"
  type        = string
  default     = "~/.ssh/id_rsa"
}

variable "webservers" {
  description = "Map of web server names to their configuration"
  type = map(object({
    content = string
  }))
  default = {
    webserver1 = { content = "webserver1" }
    webserver2 = { content = "webserver2" }
  }
}
