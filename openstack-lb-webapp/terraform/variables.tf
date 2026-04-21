variable "auth_url" {
  description = "OpenStack identity endpoint"
  type        = string
  sensitive   = true
}

variable "application_credential_id" {
  description = "OpenStack application credential ID"
  type        = string
  sensitive   = true
}

variable "application_credential_secret" {
  description = "OpenStack application credential secret"
  type        = string
  sensitive   = true
}

variable "region" {
  description = "OpenStack region"
  type        = string
}

variable "image_name" {
  description = "Image to use for all instances"
  type        = string
}

variable "web_sg_name" {
  description = "Name of the security group for web servers"
  type        = string
}

variable "lb_sg_name" {
  description = "Name of the security group for load balancer"
  type        = string
}

variable "flavor_name" {
  description = "Flavor to use for all instances"
  type        = string
}

variable "keypair_name" {
  description = "Existing OpenStack keypair name"
  type        = string
}

variable "private_network_name" {
  description = "Private network name"
  type        = string
}

variable "subnet_name" {
  description = "Name of the subnet to create"
  type        = string
}

variable "port_name" {
  description = "Name of the port to create for load balancer"
  type        = string
}

variable "web1_port_name" {
  description = "Name of the port to create for web server 1"
  type        = string
}

variable "web2_port_name" {
  description = "Name of the port to create for web server 2"
  type        = string
}

variable "private_subnet_cidr" {
  description = "CIDR of the private subnet"
  type        = string
}

variable "router_name" {
  description = "Name of the router to create"
  type        = string
}

variable "external_network_name" {
  description = "External network for floating IPs"
  type        = string
}

variable "external_network_id" {
  description = "External network ID for router gateway"
  type        = string
}

variable "ssh_allowed_cidr" {
  description = "CIDR allowed to SSH"
  type        = string
  default     = "0.0.0.0/0"
}

variable "web_http_port" {
  description = "Internal HTTP port used by web servers"
  type        = number
  default     = 80
}

variable "lb_http_port" {
  description = "External HTTP port exposed by load balancer"
  type        = number
  default     = 8082
}

variable "instance_names" {
  description = "Names of VMs to create"
  type = object({
    web1 = string
    web2 = string
    lb   = string
  })
  default = {
    web1 = "webserver1"
    web2 = "webserver2"
    lb   = "lb"
  }
}

variable "ssh_private_key_path" {
  description = "Path to private SSH key used by Ansible"
  type        = string
}