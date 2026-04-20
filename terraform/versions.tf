# ============================================================
# versions.tf — Pin provider and Terraform versions
#
# WHY A SEPARATE FILE?
# Separating version constraints into their own file is a
# widely-adopted convention. It makes it easy for anyone on
# the team to see at a glance which versions are required
# and to update them in one place.
#
# WHY PIN VERSIONS?
# IaC should be reproducible. If a new provider version
# introduces breaking changes, your `terraform apply` could
# fail — or worse, silently change behaviour. Pinning
# versions protects you from surprises.
# ============================================================

terraform {
  # Require at least Terraform 1.3 for stable `for_each` and
  # optional() support, but stay below the next major release.
  required_version = ">= 1.3.0, < 2.0.0"

  required_providers {
    openstack = {
      source  = "terraform-provider-openstack/openstack"
      version = "~> 1.53"
      # The ~> operator means "any 1.53.x patch release is OK,
      # but don't jump to 1.54 or beyond automatically."
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
  }

  # ---------------------------------------------------------------
  # REMOTE BACKEND (recommended for teams)
  # ---------------------------------------------------------------
  # In production you should store state remotely so that:
  #   1. Multiple team members can collaborate safely (state locking)
  #   2. State is not lost if your laptop dies
  #   3. Sensitive values in state are stored in a controlled location
  #
  # Example with an S3-compatible backend (works with OpenStack Swift
  # or MinIO as well):
  #
  # backend "s3" {
  #   bucket         = "my-terraform-state"
  #   key            = "webservers/terraform.tfstate"
  #   region         = "us-east-1"
  #   encrypt        = true
  #   dynamodb_table = "terraform-locks"   # for state locking
  # }
  # ---------------------------------------------------------------
}