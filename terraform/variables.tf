# ============================================================
# variables.tf — Input variables for the OpenStack web servers
#
# WHAT ARE VARIABLES?
# Variables let you parameterise your infrastructure code.
# Instead of hard-coding values (like image IDs or network
# names), you define variables and supply values at runtime.
# This makes the same code reusable across environments
# (dev, staging, production).
#
# HOW ARE VALUES SUPPLIED?
# Terraform looks for values in this order (last wins):
#   1. Default value declared here
#   2. terraform.tfvars / *.auto.tfvars files
#   3. Environment variables (TF_VAR_<name>)
#   4. -var or -var-file flags on the CLI
# ============================================================

# -----------------------------------------------------------------
# Network Configuration
# -

variable "network_name" {
  description = "Name of the OpenStack network to attach instances to"
  type        = string
}

variable "subnet_name" {
  description = "Name of the subnet to attach instances to"
  type        = string
}

variable "port_name" {
  description = "Name of the port to attach instances to (optional)"
  type        = string
  default     = null
}

variable "router_name" {
  description = "Name of the router to connect the subnet to"
  type        = string
}

# -----------------------------------------------------------------
# Instance Configuration
# -----------------------------------------------------------------

variable "image_id" {
  description = "ID of the base image (e.g., Ubuntu 22.04 LTS)"
  type        = string
  # We validate the format to catch copy-paste errors early.
  # UUIDs are 36 characters: 8-4-4-4-12 hex digits.
  validation {
    condition     = can(regex("^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$", var.image_id))
    error_message = "image_id must be a valid UUID (e.g., 'a1b2c3d4-e5f6-7890-abcd-ef1234567890')."
  }
}

variable "external_network_id" {
  description = "ID of the external network for floating IPs"
  type        = string
  validation {
    condition     = can(regex("^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$", var.external_network_id))
    error_message = "external_network_id must be a valid UUID."
  }
}

variable "flavor_name" {
  description = <<-EOT
    The 'flavor' determines the amount of CPU, RAM, and disk
    allocated to each virtual machine. Think of it like choosing
    a t-shirt size (small, medium, large) for your server.
  EOT
  type        = string
  default     = "m1.small"
}

variable "keypair_name" {
  description = <<-EOT
    Name of the SSH keypair already registered in OpenStack.
    Terraform does NOT create the keypair — it must exist beforehand.
    This keypair lets you SSH into the instances without a password.
  EOT
  type        = string
}

variable "floating_ip_pool" {
  description = <<-EOT
    The pool from which to allocate public (floating) IPs.
    Floating IPs make your instances reachable from outside
    the OpenStack private network.
  EOT
  type        = string
  default     = "public"
}

variable "ssh_user" {
  description = "Default SSH user for the chosen image (e.g., 'ubuntu' for Ubuntu images)"
  type        = string
  default     = "ubuntu"
}

# -----------------------------------------------------------------
# Web Servers Definition
# -----------------------------------------------------------------
# We use a map so that Terraform can iterate with `for_each`.
# Adding a third server is as simple as adding another entry.
# -----------------------------------------------------------------

variable "webservers" {
  description = "Map of web server keys to their configuration"
  type = map(object({
    name = string
  }))
  default = {
    webserver1 = { name = "webserver1" }
    webserver2 = { name = "webserver2" }
  }
}

# -----------------------------------------------------------------
# Security / Access Control
# -----------------------------------------------------------------

variable "allowed_ssh_cidrs" {
  description = <<-EOT
    List of CIDR blocks allowed to SSH into the servers.

    SECURITY BEST PRACTICE: Restrict SSH access to known IP
    ranges (e.g., your office or VPN CIDR). Allowing 0.0.0.0/0
    means the entire internet can attempt to connect to port 22,
    which significantly increases your attack surface.
  EOT
  type        = list(string)
  default     = ["0.0.0.0/0"] # Override this in terraform.tfvars!

  validation {
    condition = alltrue([
      for cidr in var.allowed_ssh_cidrs : can(cidrhost(cidr, 0))
    ])
    error_message = "Each entry must be a valid CIDR block (e.g., '10.0.0.0/8' or '203.0.113.5/32')."
  }
}

variable "allowed_http_cidrs" {
  description = "List of CIDR blocks allowed to access HTTP (port 80)"
  type        = list(string)
  default     = ["0.0.0.0/0"] # Public web servers are typically open

  validation {
    condition = alltrue([
      for cidr in var.allowed_http_cidrs : can(cidrhost(cidr, 0))
    ])
    error_message = "Each entry must be a valid CIDR block."
  }
}

# -----------------------------------------------------------------
# Resource Tags
# -----------------------------------------------------------------

variable "environment" {
  description = "Deployment environment label (e.g., dev, staging, prod)"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "owner" {
  description = "Team or individual responsible for these resources"
  type        = string
  default     = "devops-team"
}

variable "project_name" {
  description = "Project name used for resource naming and tagging"
  type        = string
}