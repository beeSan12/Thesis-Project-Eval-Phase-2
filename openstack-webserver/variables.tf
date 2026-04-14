############################
# OpenStack authentication #
############################

 "auth_url" ">variable "auth_url" {
  description = "OpenStack identity endpoint. Prefer setting this via OS_AUTH_URL."
  type        = string
  default     = null
  sensitive   = true
}

 "tenant_name" ">variable "tenant_name" {
  description = "OpenStack project/tenant name. Prefer setting this via environment variables."
  type        = string
  default     = null
}

 "user_name" ">variable "user_name" {
  description = "OpenStack username. Prefer setting this via OS_USERNAME."
  type        = string
  default     = null
  sensitive   = true
}

 "password" ">variable "password" {
  description = "OpenStack password. Prefer setting this via OS_PASSWORD or a secrets manager."
  type        = string
  default     = null
  sensitive   = true
}

 "domain_name" ">variable "domain_name" {
  description = "OpenStack domain name."
  type        = string
  default     = "Default"
}

 "region" ">variable "region" {
  description = "OpenStack region."
  type        = string
  default     = null
}

######################
# Compute parameters #
######################

 "instance_name" ">variable "instance_name" {
  description = "Name of the VM instance."
  type        = string
  default     = "web-01"
}

 "image_name" ">variable "image_name" {
  description = "OpenStack image name to boot from, for example ubuntu-22.04."
  type        = string
}

 "flavor_name" ">variable "flavor_name" {
  description = "OpenStack flavor name that defines CPU/RAM/disk sizing."
  type        = string
}

 "network_name" ">variable "network_name" {
  description = "OpenStack network name to attach the instance to."
  type        = string
}

 "floating_network_name" ">variable "floating_network_name" {
  description = "External network name used to allocate the floating IP."
  type        = string
}

 "instance_fixed_ip_v4" ">variable "instance_fixed_ip_v4" {
  description = "Optional fixed IPv4 address on the attached private network."
  type        = string
  default     = null
}

########################
# SSH / access control #
########################

 "ssh_key_name" ">variable "ssh_key_name" {
  description = "Existing OpenStack keypair name injected into the instance."
  type        = string
}

 "private_key_path" ">variable "private_key_path" {
  description = "Path to the SSH private key used by Ansible."
  type        = string
}

 "ssh_user" ">variable "ssh_user" {
  description = "SSH username for the chosen image, for example ubuntu or debian."
  type        = string
}

 "ssh_allowed_cidr" ">variable "ssh_allowed_cidr" {
  description = "CIDR allowed to access SSH. Restrict this to your office IP or home IP whenever possible."
  type        = string
  default     = "0.0.0.0/0"

  validation {
    condition     = can(cidrhost(var.ssh_allowed_cidr, 0))
    error_message = "ssh_allowed_cidr must be a valid IPv4 CIDR block."
  }
}

 "http_allowed_cidr" ">variable "http_allowed_cidr" {
  description = "CIDR allowed to access HTTP. For a public web server this is often 0.0.0.0/0."
  type        = string
  default     = "0.0.0.0/0"

  validation {
    condition     = can(cidrhost(var.http_allowed_cidr, 0))
    error_message = "http_allowed_cidr must be a valid IPv4 CIDR block."
  }
}

##################
# Web page input #
##################

 "web_content" ">variable "web_content" {
  description = "HTML content that Ansible will deploy to /var/www/html/index.html."
  type        = string
  default     = <<-EOT
    <html>
      <head><title>OpenStack Web Server</title></head>
      <body>
        <h1>Hello from OpenStack</h1>
        <p>Provisioned with Terraform and configured with Ansible.</p>
      </body>
    </html>
  EOT
}
