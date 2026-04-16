# Reflections and considerations

Before starting the experiment I sourced my RC file since the instructions given said:

```bash
Better options:

- use environment variables
- use `*.auto.tfvars` excluded from git
- use secret managers

For OpenStack, you can also rely on standard environment variables if preferred.
```

and after searching this means setting the OS_ variables somewhere safe, but they all exist in the RC file so I went with that.

## Issues

**1:**

After trying to run the experiment with __terraform init__ and __terraform plan -out=tfplan__ the first time with just the given files as they are I ran in to this:

```bash
beasanssi@MacBook-Air-som-tillhor-Bea terraform % terraform plan -out=tfplan
var.flavor_name
  Flavor name for the instances

  Enter a value: 

var.image_name
  Image name for the instances

  Enter a value: 

var.keypair_name
  Existing OpenStack keypair name for SSH access

  Enter a value:

var.network_name
  Network name to attach instances to

  Enter a value:

var.openstack_auth_url
  OpenStack authentication URL
```

I asked gpt why I got this in the terminal and it explained that this block in the main file was making terraform read these variables even though they are in the sourced RC file, so they overrule the RC variables. I removed the variables from the block and tried again. I got the same result in the terminal so I tried removing the variables from __variables.tf__ before running the commands again.

**2:**

I now ran into this issue:

```bash
│ Error: Error trying to get network information from the Network API: Could not find any matching network for name private-network-gpt-rag2
│ 
│   with openstack_compute_instance_v2.webservers["webserver1"],
│   on main.tf line 39, in resource "openstack_compute_instance_v2" "webservers":
│   39: resource "openstack_compute_instance_v2" "webservers" {
│ 
╵
╷
│ Error: Error trying to get network information from the Network API: Could not find any matching network for name private-network-gpt-rag2
│ 
│   with openstack_compute_instance_v2.webservers["webserver2"],
│   on main.tf line 39, in resource "openstack_compute_instance_v2" "webservers":
│   39: resource "openstack_compute_instance_v2" "webservers" {
│ 
╵
```

This stems from the fact that the is no resource for the network in main. So I added this before running the commands again.

```bash
resource "openstack_networking_network_v2" "private_net" {
  name = var.network_name
}
```

**3:**

I now ran into a new issue:

```bash
╷
│ Error: Error creating OpenStack server: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers], error message: {"badRequest": {"code": 400, "message": "Network 78cb93b6-16c8-432a-8211-adab8d84ea78 requires a subnet in order to boot instances on."}}
│ 
│   with openstack_compute_instance_v2.webservers["webserver1"],
│   on main.tf line 43, in resource "openstack_compute_instance_v2" "webservers":
│   43: resource "openstack_compute_instance_v2" "webservers" {
│ 
╵
╷
│ Error: Error creating OpenStack server: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers], error message: {"badRequest": {"code": 400, "message": "Network 78cb93b6-16c8-432a-8211-adab8d84ea78 requires a subnet in order to boot instances on."}}
│ 
│   with openstack_compute_instance_v2.webservers["webserver2"],
│   on main.tf line 43, in resource "openstack_compute_instance_v2" "webservers":
│   43: resource "openstack_compute_instance_v2" "webservers" {
│ 
╵
```

The resources are missing a subnet. So I added this under the network resource:

```bash
resource "openstack_networking_subnet_v2" "private_subnet" {
  name       = var.subnet_name
  network_id = openstack_networking_network_v2.private_net.id
  cidr       = "192.168.10.0/24"
  ip_version = 4
}
```

And then tried running the commands again.

**4:**

```bash
│ Error: Error creating OpenStack server: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers], error message: {"badRequest": {"code": 400, "message": "Network 38811625-6a90-4f5e-843d-217f5c8e9877 requires a subnet in order to boot instances on."}}
│ 
│   with openstack_compute_instance_v2.webservers["webserver2"],
│   on main.tf line 50, in resource "openstack_compute_instance_v2" "webservers":
│   50: resource "openstack_compute_instance_v2" "webservers" {
│ 
╵
╷
│ Error: Error creating OpenStack server: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers], error message: {"badRequest": {"code": 400, "message": "Network 38811625-6a90-4f5e-843d-217f5c8e9877 requires a subnet in order to boot instances on."}}
│ 
│   with openstack_compute_instance_v2.webservers["webserver1"],
│   on main.tf line 50, in resource "openstack_compute_instance_v2" "webservers":
│   50: resource "openstack_compute_instance_v2" "webservers" {
│ 
╵
```

This appears to be connected to how the network is referred to in the webservers resource. It uses name but should be using ID as the error message shows. So I used this as suggested from GPT:

```bash
uuid = openstack_networking_network_v2.private_net.id
```

and then tried running the commands again.

**5:**


```bash
```


```bash
```


```bash
```


```bash
```