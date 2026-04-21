# OpenStack authentication values are marked sensitive because they should
# not be casually displayed in CLI output or logs.
variable "openstack_auth_url" {
  description = "OpenStack identity endpoint URL"
  type        = string
  sensitive   = true
}

variable "openstack_region" {
  description = "OpenStack region name"
  type        = string
}

variable "openstack_tenant_name" {
  description = "OpenStack project/tenant name"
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

# We assume the SSH keypair already exists in OpenStack.
variable "keypair_name" {
  description = "Existing OpenStack keypair name"
  type        = string
}

# This is only a filesystem path on the machine running Ansible.
# It is not uploaded to OpenStack by Terraform.
variable "private_key_path" {
  description = "Path to the SSH private key matching keypair_name"
  type        = string
}

variable "image_name" {
  description = "OpenStack image name to boot instances from"
  type        = string
}

variable "flavor_name" {
  description = "OpenStack flavor for all instances"
  type        = string
}

variable "network_name" {
  description = "Internal/private network name used by the instances"
  type        = string
}

# This CIDR is used to restrict web server HTTP access to the internal network only.
variable "subnet_cidr" {
  description = "Internal subnet CIDR allowed to access web servers on the web port"
  type        = string
}

variable "external_network_name" {
  description = "External network/pool used for the load balancer floating IP"
  type        = string
}

variable "ssh_user" {
  description = "Default SSH user for the chosen image"
  type        = string
  default     = "ubuntu"
}

# Port values are defined once here and reused everywhere else.
variable "web_port" {
  description = "Port used by the backend web servers"
  type        = number
  default     = 80
}

variable "lb_port" {
  description = "Public port exposed by the load balancer"
  type        = number
  default     = 8082
}

# Optional names help keep resources predictable and easy to identify.
variable "webserver1_name" {
  description = "Instance name for the first web server"
  type        = string
  default     = "webserver1"
}

variable "webserver2_name" {
  description = "Instance name for the second web server"
  type        = string
  default     = "webserver2"
}

variable "loadbalancer_name" {
  description = "Instance name for the load balancer"
  type        = string
  default     = "loadbalancer"
}