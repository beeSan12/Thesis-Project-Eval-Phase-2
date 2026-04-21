variable "external_network_name" {
  description = "Name of the external/public network"
  type        = string
}

variable "image_name" {
  description = "Name of the OS image to use"
  type        = string
}

variable "flavor_name" {
  description = "Name of the instance flavor"
  type        = string
}

variable "keypair_name" {
  description = "Name of the SSH keypair to use"
  type        = string
}

variable "ansible_user" {
  description = "Username for Ansible SSH connections"
  type        = string
}

variable "private_key_path" {
  description = "Path to the private SSH key file"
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