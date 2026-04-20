# Reflections and Considerations

## Issues

The instructions start by saying:

```bash
I am assuming you already have these OpenStack resources available:

- an image
- a flavor
- an SSH keypair
- one private network + subnet
- one external network for floating IP access

I am also assuming only the load balancer gets a floating IP, while the web servers stay private.
```

I don't have a private network with subnet, nor do I have a flavor. So I started by checking the list of flavors and choosing one (openstack flavor list). I went with _c1-r1-d10_. I then checked the documentation on __registry.terraform.io__ on how to set up a private network with subnet. It looked like this:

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

I updated the variables, sourced my rc files with the OpenStack credentials and then ran terraform commands to see if it works.

**1:**

```bash
```

```bash
```

**2:**

```bash
```

```bash
```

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
