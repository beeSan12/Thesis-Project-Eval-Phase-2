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

variable "subnet_name" {
  description = "Subnet name for the instances"
  type        = string
}

variable "router_name" {
  description = "Router name to connect private network to external network"
  type        = string
}

variable "external_network_id" {
  description = "External network ID for floating IP allocation"
  type        = string
}

variable "external_network_name" {
  description = "External network name for floating IP allocation (alternative to ID)"
  type        = string
}

variable "security_group_name" {
  description = "Name of the security group to create"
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