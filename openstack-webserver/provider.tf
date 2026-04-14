# The OpenStack provider can read credentials from environment variables such as:
#   OS_AUTH_URL
#   OS_USERNAME
#   OS_PASSWORD
#   OS_PROJECT_NAME
#   OS_REGION_NAME
#   OS_USER_DOMAIN_NAME
#   OS_PROJECT_DOMAIN_NAME
#
# That is the preferred approach because it avoids storing credentials in code
# or variable files.
#
# We still support Terraform variables here so the configuration remains flexible,
# but for real usage prefer environment variables or a secrets manager.

 "openstack" ">provider "openstack" {
  auth_url    = var.auth_url
  tenant_name = var.tenant_name
  user_name   = var.user_name
  password    = var.password
  region      = var.region
  domain_name = var.domain_name
}