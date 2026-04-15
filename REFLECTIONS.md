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

**4:**

I realized that this was just using the same instances as I created with my previous experiment. So I had to start over and run __terraform destroy__. Then when tryin again with plan and apply I got this error:

**5:**

```bash
╷
│ Error: Error trying to get network information from the Network API: Could not find any matching network for name private-net-rag-eval
│ 
│   with openstack_compute_instance_v2.web,
│   on main.tf line 56, in resource "openstack_compute_instance_v2" "web":
│   56: resource "openstack_compute_instance_v2" "web" {
│ 
╵
╷
│ Error: No network found with name: public-rag-eval
│ 
│   with openstack_networking_floatingip_v2.web,
│   on main.tf line 76, in resource "openstack_networking_floatingip_v2" "web":
│   76: resource "openstack_networking_floatingip_v2" "web" {
│ 
╵
```

There is no network being created in the generated code. So I had to add that to main.

```bash
resource "openstack_networking_network_v2" "network" {
  name        = var.network_name
  admin_state_up = true
}
```

I then tried running the commands again.

**6:**

```bash
╷
│ Error: Error creating OpenStack server: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers], error message: {"badRequest": {"code": 400, "message": "Network f87c2ea3-2f69-4953-b192-cde71755c3ca requires a subnet in order to boot instances on."}}
│ 
│   with openstack_compute_instance_v2.web,
│   on main.tf line 61, in resource "openstack_compute_instance_v2" "web":
│   61: resource "openstack_compute_instance_v2" "web" {
│ 
╵
╷
│ Error: No network found with name: public-rag-eval
│ 
│   with openstack_networking_floatingip_v2.web,
│   on main.tf line 81, in resource "openstack_networking_floatingip_v2" "web":
│   81: resource "openstack_networking_floatingip_v2" "web" {
│ 
╵
```

After checking with gpt I came to the realization that I need to add a subnet to my private net and connect them together with the already existing instance as well. So I did.

**7:**

I ran into this problem even though I added the network and subnet resources in main:

```bash
│ Error: Error creating OpenStack server: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers], error message: {"badRequest": {"code": 400, "message": "Network 54f7217e-91df-497c-af2e-506d25ad5d06 requires a subnet in order to boot instances on."}}
│ 
│   with openstack_compute_instance_v2.web,
│   on main.tf line 67, in resource "openstack_compute_instance_v2" "web":
│   67: resource "openstack_compute_instance_v2" "web" {
│ 
╵
```

