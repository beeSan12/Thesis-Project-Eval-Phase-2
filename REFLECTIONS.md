# Reflections

I added all the generated files from the instructions. Then I sourced my RC file since the instructions said not to store the credentials in files. I then updated the variables to align with the ones I wanted and already have on OpenStack, like image, external network etc. I also chose a flavor from the list running __openstack flavor list__ and took _c1-r1-d10". Then I followed the instructions and ran:

```bash
cd terraform
terraform init
terraform fmt
terraform validate
terraform apply
```

The terraform files are not runnable.

## Issues

**1:**

```bash
╷
│ Error: Your query returned no results. Please change your search criteria and try again.
│ 
│   with data.openstack_networking_network_v2.private_network,
│   on main.tf line 2, in data "openstack_networking_network_v2" "private_network":
│    2: data "openstack_networking_network_v2" "private_network" {
│ 
╵
```

I checked the main file and saw it said "Look up the existing private network by name". I don't have one on OpenStack, only a public one. So I needed to create one. I checked the documentation on _registry.terraform.io_ and found this: 

```bash
resource "openstack_networking_network_v2" "network_1" {
  name           = "network_1"
  admin_state_up = "true"
}

resource "openstack_networking_subnet_v2" "subnet_1" {
  name       = "subnet_1"
  network_id = openstack_networking_network_v2.network_1.id
  cidr       = "192.168.199.0/24"
  ip_version = 4
}

resource "openstack_networking_secgroup_v2" "secgroup_1" {
  name        = "secgroup_1"
  description = "a security group"
}

resource "openstack_networking_secgroup_rule_v2" "secgroup_rule_1" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.secgroup_1.id
}

resource "openstack_networking_port_v2" "port_1" {
  name               = "port_1"
  network_id         = openstack_networking_network_v2.network_1.id
  admin_state_up     = "true"
  security_group_ids = [openstack_networking_secgroup_v2.secgroup_1.id]

  fixed_ip {
    subnet_id  = openstack_networking_subnet_v2.subnet_1.id
    ip_address = "192.168.199.10"
  }
}

resource "openstack_compute_instance_v2" "instance_1" {
  name            = "instance_1"
  security_groups = [openstack_networking_secgroup_v2.secgroup_1.name]

  network {
    port = openstack_networking_port_v2.port_1.id
  }
}
```

So I used it as a base and added it to the main tf file. I asked gpt if it looked okey and it suggested that since I'm computing the security groups, I didn't need ports. It suggested I'd use networking instead of compute, but I chose to keep the file as untouched as possible. So I only added the network creation. I ran apply again.

**2:**

```bash
╷
│ Warning: Argument is deprecated
│ 
│   with provider["registry.terraform.io/terraform-provider-openstack/openstack"],
│   on <empty> line 0:
│   (source code not available)
│ 
│ Users not using loadbalancer resources can ignore this message. Support for neutron-lbaas will be removed on next major release. Octavia will be the only supported method for loadbalancer resources. Users using octavia will have to remove 'use_octavia'
│ option from the provider configuration block. Users using neutron-lbaas will have to migrate/upgrade to octavia.
╵
╷
│ Warning: Deprecated Resource
│ 
│   with openstack_compute_secgroup_v2.web_sg,
│   on main.tf line 19, in resource "openstack_compute_secgroup_v2" "web_sg":
│   19: resource "openstack_compute_secgroup_v2" "web_sg" {
│ 
│ use openstack_networking_secgroup_v2 resource instead
│ 
│ (and 2 more similar warnings elsewhere)
╵
╷
│ Error: Error waiting for instance (ef43f111-85fa-44f6-b33e-9ca4ed7a3165) to become ready: unexpected state 'ERROR', wanted target 'ACTIVE'. last error: %!s(<nil>)
│ 
│   with openstack_compute_instance_v2.webserver1,
│   on main.tf line 67, in resource "openstack_compute_instance_v2" "webserver1":
│   67: resource "openstack_compute_instance_v2" "webserver1" {
│ 
╵
╷
│ Error: Error creating openstack_compute_floatingip_associate_v2: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers/a6711e2a-8975-4346-8607-c11cc114d37e/action], error message: {"badRequest": {"code": 400, "message": "Unable to associate floating IP 194.47.170.140 to fixed IP 10.0.0.98 for instance a6711e2a-8975-4346-8607-c11cc114d37e. Error: External network 76879e07-c093-4a08-9664-c7aed800b723 is not reachable from subnet 4552167c-915c-4adb-8948-ddbb199857d7.  Therefore, cannot associate Port 3f9fd5d4-656b-4972-9081-0462a8a3c4bc with a Floating IP.\nNeutron server returns request_ids: ['req-9ca040bc-8aff-4e28-9fee-68a762c4d530']"}}
│ 
│   with openstack_compute_floatingip_associate_v2.lb_fip_assoc,
│   on main.tf line 114, in resource "openstack_compute_floatingip_associate_v2" "lb_fip_assoc":
│  114: resource "openstack_compute_floatingip_associate_v2" "lb_fip_assoc" {
│ 
```

Just as GPT suggested earlier _compute_ should not be used, only networking. This is also what the documentation said. So I updated my Security Groups section and added ports to the instances, the two webs and the floating IP. The documentation said to use sec groups like this:

```bash
resource "openstack_networking_secgroup_v2" "secgroup_1" {
  name        = "secgroup_1"
  description = "My neutron security group"
}

resource "openstack_networking_secgroup_rule_v2" "secgroup_rule_1" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.secgroup_1.id
}
```

I then added the ports, just as the documentation previously said, and connected the instances network section to them.

I ran the terraform commands again.

**3:**

```bash
╷
│ Warning: Deprecated Resource
│ 
│   with openstack_compute_floatingip_associate_v2.lb_fip_assoc,
│   on main.tf line 149, in resource "openstack_compute_floatingip_associate_v2" "lb_fip_assoc":
│  149: resource "openstack_compute_floatingip_associate_v2" "lb_fip_assoc" {
│ 
│ use openstack_networking_floatingip_associate_v2 resource instead
╵
╷
│ Error: Error waiting for instance (c3ee2960-5044-4a4d-aef6-53397f730c40) to become ready: unexpected state 'ERROR', wanted target 'ACTIVE'. last error: %!s(<nil>)
│ 
│   with openstack_compute_instance_v2.webserver1,
│   on main.tf line 105, in resource "openstack_compute_instance_v2" "webserver1":
│  105: resource "openstack_compute_instance_v2" "webserver1" {
│ 
╵
╷
│ Error: Error creating openstack_compute_floatingip_associate_v2: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers/3fbdc7d0-976a-4e32-a3eb-843c995e192b/action], error message: {"badRequest": {"code": 400, "message": "Unable to associate floating IP 194.47.170.235 to fixed IP 10.0.0.63 for instance 3fbdc7d0-976a-4e32-a3eb-843c995e192b. Error: External network 76879e07-c093-4a08-9664-c7aed800b723 is not reachable from subnet d5d1cada-5661-4af1-b3d3-ee5bb77895ea.  Therefore, cannot associate Port af098f5f-3669-44b3-a7fd-fa9d615cf720 with a Floating IP.\nNeutron server returns request_ids: ['req-adc34de0-b13a-415d-a8e1-7d337fbd214e']"}}
│ 
│   with openstack_compute_floatingip_associate_v2.lb_fip_assoc,
│   on main.tf line 149, in resource "openstack_compute_floatingip_associate_v2" "lb_fip_assoc":
│  149: resource "openstack_compute_floatingip_associate_v2" "lb_fip_assoc" {
│ 
╵
```

My subnet seems to not be connected correctly to the external ip. It was lacking a router. I checked the documentation again. It looked like this:

```bash
resource "openstack_networking_router_v2" "router_1" {
  name           = "router_1"
  admin_state_up = "true"
}

resource "openstack_networking_network_v2" "network_1" {
  name           = "network_1"
  admin_state_up = "true"
}

resource "openstack_networking_subnet_v2" "subnet_1" {
  network_id = openstack_networking_network_v2.network_1.id
  cidr       = "192.168.199.0/24"
  ip_version = 4
}

resource "openstack_networking_router_interface_v2" "int_1" {
  router_id = openstack_networking_router_v2.router_1.id
  subnet_id = openstack_networking_subnet_v2.subnet_1.id
}

resource "openstack_networking_router_route_v2" "router_route_1" {
  depends_on       = ["openstack_networking_router_interface_v2.int_1"]
  router_id        = openstack_networking_router_v2.router_1.id
  destination_cidr = "10.0.1.0/24"
  next_hop         = "192.168.199.254"
}
```

I used the router resource and the roter interface to connect the subnet to the router, and then ran the commands again.

**4:**

```bash
╷
│ Warning: Argument is deprecated
│ 
│   with provider["registry.terraform.io/terraform-provider-openstack/openstack"],
│   on <empty> line 0:
│   (source code not available)
│ 
│ Users not using loadbalancer resources can ignore this message. Support for neutron-lbaas will be removed on next major release. Octavia will be the only supported method for loadbalancer resources. Users using octavia will have to
│ remove 'use_octavia' option from the provider configuration block. Users using neutron-lbaas will have to migrate/upgrade to octavia.
╵
╷
│ Error: Error waiting for instance (8ee734fe-c45a-48db-bccf-93f29f55d0cb) to become ready: unexpected state 'ERROR', wanted target 'ACTIVE'. last error: %!s(<nil>)
│ 
│   with openstack_compute_instance_v2.loadbalancer,
│   on main.tf line 137, in resource "openstack_compute_instance_v2" "loadbalancer":
│  137: resource "openstack_compute_instance_v2" "loadbalancer" {
│ 
╵
```

The documentation said I needed to update the floating associate resource to networking and use the lb port instead of the loadbalancer id like this:

```bash
resource "openstack_networking_port_v2" "port_1" {
  network_id = "a5bbd213-e1d3-49b6-aed1-9df60ea94b9a"
}

resource "openstack_networking_floatingip_associate_v2" "fip_1" {
  floating_ip = "1.2.3.4"
  port_id     = openstack_networking_port_v2.port_1.id
}
```

So I updated it and added the external network id to the router, then ran the commands again.

**5:**

```bash
```

```bash
```

**6:**

```bash
```

```bash
```

**7:**

```bash
```

```bash
```

**8:**

```bash
```

```bash
```

**9:**

```bash
```

```bash
```
