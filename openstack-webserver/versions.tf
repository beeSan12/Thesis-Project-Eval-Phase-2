terraform {
  # Pin Terraform to a modern version range so behavior is more predictable
  # across machines and CI/CD pipelines.
  required_version = ">= 1.5.0"

  required_providers {
    openstack = {
      source  = "terraform-provider-openstack/openstack"
      version = "~> 1.54"
    }

    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}