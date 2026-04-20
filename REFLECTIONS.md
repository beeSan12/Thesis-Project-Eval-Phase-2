# Reflections and considerations

## Issues

I set up all the files according to the structure given in the instructions. Then I sourced my RC file since the OpenStack credentials should be protected. Then I used _terraform.tfvars.example_ to create create a tfvars file and used the correct variables there. I used the public networks id from OpenStack, the image id i found there as well and my keypair. I then proceeded with the next step in the instructions.

**1:**

When running _terraform plan -out=tfplan_ I got this errors:

```bash
╷
│ Error: unable to load clouds.yaml: no clouds.yml file found: file does not exist
│ 
│   with provider["registry.terraform.io/terraform-provider-openstack/openstack"],
│   on main.tf line 103, in provider "openstack":
│  103: provider "openstack" {
│ 
╵
╷
│ Error: Invalid value for variable
│ 
│   on terraform.tfvars line 17:
│   17: image_id         = "Ubuntu server 24.04.3 autoupgrade"
│     ├────────────────
│     │ var.image_id is "Ubuntu server 24.04.3 autoupgrade"
│ 
│ image_id must be a valid UUID (e.g., 'a1b2c3d4-e5f6-7890-abcd-ef1234567890').
│ 
│ This was checked by the validation rule at variables.tf:55,3-13.
```

I updated my variables in tfvars and used the image's id instead of name. Also I removed the cloud variable since I chose to source my rc file instead of exporting the OpenStack credentials. I also removed the provider configuration in main because of the same reason.
I then ran plan again and apply.

**2:**

```bash
╷
│ Error: Unable to find flavor with name m1.small
│ 
│   with openstack_compute_instance_v2.webserver["webserver1"],
│   on main.tf line 172, in resource "openstack_compute_instance_v2" "webserver":
│  172: resource "openstack_compute_instance_v2" "webserver" {
│ 
╵
╷
│ Error: Unable to find flavor with name m1.small
│ 
│   with openstack_compute_instance_v2.webserver["webserver2"],
│   on main.tf line 172, in resource "openstack_compute_instance_v2" "webserver":
│  172: resource "openstack_compute_instance_v2" "webserver" {
│ 
╵
```

The _m1.small_ flavor does not exist so I checked the list running _openstack flavor list_ to choose a working flavor. I chose randomly (c1-r1-d10) and ran the commands again.

```bash
╷
│ Error: Error waiting for instance (4466ece5-d4dd-4851-90a0-df10d3671edd) to become ready: unexpected state 'ERROR', wanted target 'ACTIVE'. last error: %!s(<nil>)
│ 
│   with openstack_compute_instance_v2.webserver["webserver1"],
│   on main.tf line 172, in resource "openstack_compute_instance_v2" "webserver":
│  172: resource "openstack_compute_instance_v2" "webserver" {
│ 
╵
╷
│ Error: Error waiting for instance (2623477c-a443-4bb7-83f7-933dc59257ed) to become ready: unexpected state 'ERROR', wanted target 'ACTIVE'. last error: %!s(<nil>)
│ 
│   with openstack_compute_instance_v2.webserver["webserver2"],
│   on main.tf line 172, in resource "openstack_compute_instance_v2" "webserver":
│  172: resource "openstack_compute_instance_v2" "webserver" {
│ 
╵
```

I kept getting the same error. So I checked the network ids as gpt suggested with _openstack network show <the networks id>_ and got that the network was external. Therefore it keeps on failing. So I needed to create a private network, a subnet, a router and a router interface to connect the subnet. I checked the documentation on _registry.openstack.io_ which looked like this:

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

So I used it as a guide and started working. I only used the network, subnet and router as base since I already had security groups and instance resources. I updated the uuid in the webserver instance since I don't know the private networks id before creating it, so instead I referred to the instance created before __uuid = openstack_networking_network_v2.network.id__. The I ran destroy and tried buiding again.

**3:**

```bash
```

```bash
```

**4:**

```bash
```

```bash
```

```bash
```

**5:**

```bash
```


**6:**

```bash
```

```bash
```

```bash
```