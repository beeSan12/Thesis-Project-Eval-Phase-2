# Reflections and Considerations

## Issues

**1:**

When running __terraform validate__ after setting up all the generated IaC i got this result:

```bash
beasanssi@MacBook-Air-som-tillhor-Bea openstack-webserver % terraform validate
╷
│ Warning: Deprecated Resource
│ 
│   with openstack_compute_floatingip_associate_v2.web,
│   on main.tf line 81, in resource "openstack_compute_floatingip_associate_v2" "web":
│   81: resource "openstack_compute_floatingip_associate_v2" "web" {
│ 
│ use openstack_networking_floatingip_associate_v2 resource instead
╵
╷
│ Warning: Argument is deprecated
│ 
│   with provider["registry.terraform.io/terraform-provider-openstack/openstack"],
│   on provider.tf line 16, in provider "openstack":
│   16: provider "openstack" {
│ 
│ Users not using loadbalancer resources can ignore this message. Support for neutron-lbaas will be removed on next major release. Octavia will be the only supported method for loadbalancer
│ resources. Users using octavia will have to remove 'use_octavia' option from the provider configuration block. Users using neutron-lbaas will have to migrate/upgrade to octavia.
╵
Success! The configuration is valid, but there were some validation warnings as shown above.
```

**2:**
When trying to run __terraform init__ I got these errors:

```bash
Initializing the backend...
╷
│ Error: Terraform encountered problems during initialisation, including problems
│ with the configuration, described below.
│ 
│ The Terraform configuration must be valid before initialization so that
│ Terraform can determine which modules and providers need to be installed.
│ 
│ 
╵
╷
│ Error: Invalid argument name
│ 
│   on main.tf line 5:
│    5: "openstack_networking_secgroup_v2" resource "openstack_networking_secgroup_v2" "web" {
│ 
│ Argument names must not be quoted.
╵
╷
│ Error: Invalid argument name
│ 
│   on outputs.tf line 5:
│    5:  "instance_name" output "instance_name" {
│ 
│ Argument names must not be quoted.
╵
╷
│ Error: Invalid argument name
│ 
│   on provider.tf line 16:
│   16:  "openstack" ">provider "openstack" {
│ 
│ Argument names must not be quoted.
╵
```

This was becaus in the generated IaC files the instructions looked like this e.g.:

```bash
 "auth_url" ">variable "auth_url" {
  description = "OpenStack identity endpoint. Prefer setting this via OS_AUTH_URL."
  type        = string
  default     = null
  sensitive   = true
}
```

This was only in the MD preview, which I used for creating all the files. In the normal MD there is no extra variable or extra citations. So I updated them all.

**3:**

After running __terraform init__ and then __terraform plan__ I got this error:

```bash
╷
│ Error: One of 'auth_url' or 'cloud' must be specified
│ 
│   with provider["registry.terraform.io/terraform-provider-openstack/openstack"],
│   on provider.tf line 16, in provider "openstack":
│   16: provider "openstack" {
│ 
```

I needed to source my RC file, which I then did and ran __terraform plan__ again. This worked so I continued with the next step in the instructions.

When running __terraform apply_ I got this result:

```bash

Apply complete! Resources: 10 added, 0 changed, 0 destroyed.

Outputs:

ansible_inventory_file = "./inventory.ini"
floating_ip = "194.47.171.47"
generated_web_content_file = "./generated-index.html"
instance_id = "690a0e28-fae1-44e0-a33e-236c874dde65"
instance_name = "web-01"
```
