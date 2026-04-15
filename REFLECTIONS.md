# Reflections and Conclusions

## Guidance and help from ChatGPT - 5.4

### Issues

**1:**

When running __terraform apply__ after following the provded steps in the instructions given from RAW LLM (GPT) I got this error

```bash
╷
│ Error: Error creating OpenStack networking client: Authentication failed
│ 
│   with openstack_networking_secgroup_v2.web_sg,
│   on main.tf line 1, in resource "openstack_networking_secgroup_v2" "web_sg":
│    1: resource "openstack_networking_secgroup_v2" "web_sg" {
│ 
╵
╷
│ Error: Error creating OpenStack network client: Authentication failed
│ 
│   with openstack_networking_floatingip_v2.web_fip,
│   on main.tf line 41, in resource "openstack_networking_floatingip_v2" "web_fip":
│   41: resource "openstack_networking_floatingip_v2" "web_fip" {
│ 
╵
```

I therfore tried sourcing my RC file, even though the instructions from raw llm did not state that I should. That got me a bit further.

**2:**
Then next issue was

```bash
╷
│ Error: Unable to find flavor with name m1.small
│ 
│   with openstack_compute_instance_v2.web,
│   on main.tf line 26, in resource "openstack_compute_instance_v2" "web":
│   26: resource "openstack_compute_instance_v2" "web" {
│ 
```

The provided flavor in the genereated tfvars example chose a flavor that does not exist. After asking gpt about this I got the suggestion to run

```bash
openstack flavor list
```

To get a list with existing flavors. I chose one randomly _c1-r2-d20_ and ran terraform apply again.

**3:**
After running __terraform apply__ again I got this new error:

```bash
Error: Error trying to get network information from the Network API: Could not find any matching network for name private-net
│ 
│   with openstack_compute_instance_v2.web,
│   on main.tf line 26, in resource "openstack_compute_instance_v2" "web":
│   26: resource "openstack_compute_instance_v2" "web" {
│ 
```

After checking with OpenAI I realized that the provided IaC does not create a network instance, it apperantly assumes that there already exists one and you should therefor use that one instead.

**4:**

I tried again with my self creating a network like this: 

```bash
resource "openstack_networking_network_v2" "network" {
  name        = var.network_name
  admin_state_up = true
}
```

The next error I got was:

```bash
 Error: Error creating OpenStack server: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers], error message: {"badRequest": {"code": 400, "message": "Network 0cce4106-4bc5-47e8-90e4-dc4a563d653d requires a subnet in order to boot instances on."}}
│ 
│   with openstack_compute_instance_v2.web,
│   on main.tf line 31, in resource "openstack_compute_instance_v2" "web":
│   31: resource "openstack_compute_instance_v2" "web" {
```

**5:**

Next issue i ran into:

```bash
│ Error: Error creating OpenStack server: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers], error message: {"badRequest": {"code": 400, "message": "Network 0cce4106-4bc5-47e8-90e4-dc4a563d653d requires a subnet in order to boot instances on."}}
│ 
│   with openstack_compute_instance_v2.web,
│   on main.tf line 31, in resource "openstack_compute_instance_v2" "web":
│   31: resource "openstack_compute_instance_v2" "web" {
│ 
```

I therefor created a subnet:

```bash
resource "openstack_networking_subnet_v2" "subnet" {
  name = var.subnet_name
  network_id = openstack_networking_network_v2.network.id
  ip_version = 4
}
```

I added the name in the variables and ran the commands again

**6:**

```bash
╷
│ Error: Error creating openstack_networking_subnet_v2: Bad request with: [POST https://cumulus.lnu.se:9696/v2.0/subnets], error message: {"NeutronError": {"type": "BadRequest", "message": "Bad subnets request: a subnetpool must be specified in the absence of a cidr.", "detail": ""}}
│ 
│   with openstack_networking_subnet_v2.subnet,
│   on main.tf line 6, in resource "openstack_networking_subnet_v2" "subnet":
│    6: resource "openstack_networking_subnet_v2" "subnet" {
│ 
╵
╷
│ Error: Error creating OpenStack server: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers], error message: {"badRequest": {"code": 400, "message": "Network 00fab441-35af-40ad-8b6a-fd416a53ed9d requires a subnet in order to boot instances on."}}
│ 
│   with openstack_compute_instance_v2.web,
│   on main.tf line 37, in resource "openstack_compute_instance_v2" "web":
│   37: resource "openstack_compute_instance_v2" "web" {
│ 
╵
```

I asked ChatGPT what a subnet pool and cidr is. It explained that CIDR is the way to write an IP adress with it's size. The usual way is to use _cidr       = "192.168.1.0/24"_ so I added it to my subnet to see if it helps. And i ran the commands again.

**7:**

Next issue:

```bash
Error: Error creating OpenStack server: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers], error message: {"badRequest": {"code": 400, "message": "Network 629620b1-d704-43f3-aed2-ed6512402f03 requires a subnet in order to boot instances on."}}
│ 
│   with openstack_compute_instance_v2.web,
│   on main.tf line 38, in resource "openstack_compute_instance_v2" "web":
│   38: resource "openstack_compute_instance_v2" "web" {
│ 
╵
```

When asking ChatGPT I got the suggestion to change this:

```bash
resource "openstack_compute_instance_v2" "web" {
  name        = var.instance_name
  image_name  = var.image_name
  flavor_name = var.flavor_name
  key_pair    = var.ssh_key_name

  security_groups = [
    openstack_networking_secgroup_v2.web_sg.name
  ]

  network {
    name = var.network_name
  }
}
```

to this instead because the virtual machine might be connecting to another network with the same name, or maybe it's just not clear enaugh.

```bash
resource "openstack_compute_instance_v2" "web" {
  name        = var.instance_name
  image_name  = var.image_name
  flavor_name = var.flavor_name
  key_pair    = var.ssh_key_name

  security_groups = [
    openstack_networking_secgroup_v2.web_sg.name
  ]

  network {
    name = openstack_networking_network_v2.network.id
  }
}
```

I did as it suggested and ran the commands again. After trying I got the same error again. Now ChatGPT suggested that i use UUID insted of name in the same code as before. So i tried this and ran the commands again.
