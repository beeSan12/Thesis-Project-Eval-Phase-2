variable "openstack_auth_url" {
  description = "OpenStack authentication URL"
  type        = string
  sensitive   = true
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

variable "openstack_tenant_name" {
  description = "OpenStack project/tenant name"
  type        = string
  sensitive   = true
}

variable "openstack_region" {
  description = "OpenStack region"
  type        = string
}

variable "openstack_domain_name" {
  description = "OpenStack domain name"
  type        = string
  default     = "Default"
}

variable "image_name" {
  description = "Image name for the instances"
  type        = string
}

variable "flavor_name" {
  description = "Flavor name for the instances"
  type        = string
}

variable "network_name" {
  description = "Network name to attach instances to"
  type        = string
}

variable "keypair_name" {
  description = "Existing OpenStack keypair name for SSH access"
  type        = string
}

variable "ssh_private_key_file" {
  description = "Path to SSH private key used by Ansible"
  type        = string
}

variable "servers" {
  description = "Map of servers to create"
  type = map(object({
    html_content = string
  }))
  default = {
    webserver1 = {
      html_content = "<html><body><h1>webserver1</h1></body></html>"
    }
    webserver2 = {
      html_content = "<html><body><h1>webserver2</h1></body></html>"
    }
  }
}

variable "ansible_user" {
  description = "Remote SSH user for Ansible"
  type        = string
  default     = "ubuntu"
}