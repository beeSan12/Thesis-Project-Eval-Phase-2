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

When running _terraform apply_ I ran into this error:

```bash
│ Error: Value for unconfigurable attribute
│ 
│   with data.openstack_networking_network_v2.private,
│   on main.tf line 10, in data "openstack_networking_network_v2" "private":
│   10:   admin_state_up = "true"
│ 
│ Can't configure a value for "admin_state_up": its value will be decided automatically based on the result of applying this configuration.
╵
╷
│ Error: Reference to undeclared resource
│ 
│   on main.tf line 15, in resource "openstack_networking_subnet_v2" "subnet":
│   15:   network_id = openstack_networking_network_v2.network_1.id
│ 
│ A managed resource "openstack_networking_network_v2" "network_1" has not been declared in the root module.
╵
╷
│ Error: Reference to undeclared resource
│ 
│   on main.tf line 76, in resource "openstack_networking_port_v2" "port":
│   76:   network_id         = openstack_networking_network_v2.network_1.id
│ 
│ A managed resource "openstack_networking_network_v2" "network_1" has not been declared in the root module.
╵
╷
│ Error: Reference to undeclared resource
│ 
│   on main.tf line 78, in resource "openstack_networking_port_v2" "port":
│   78:   security_group_ids = [openstack_networking_secgroup_v2.secgroup_1.id]
│ 
│ A managed resource "openstack_networking_secgroup_v2" "secgroup_1" has not been declared in the root module.
╵
╷
│ Error: Reference to undeclared resource
│ 
│   on main.tf line 81, in resource "openstack_networking_port_v2" "port":
│   81:     subnet_id  = openstack_networking_subnet_v2.subnet_1.id
│ 
│ A managed resource "openstack_networking_subnet_v2" "subnet_1" has not been declared in the root module.
```

I removed the unused data sources and updated the resources using them to now use my created private network and subnet. Also I removed the provider part in the begining since these credentials are present in the sourced rc file

**2:**

```bash
╷
│ Error: Error creating openstack_compute_floatingip_associate_v2: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers/af9e3cf9-8233-4727-8d0e-047e14706cc3/action], error message: {"badRequest": {"code": 400, "message": "Unable to associate floating IP 194.47.171.50 to fixed IP 192.168.199.102 for instance af9e3cf9-8233-4727-8d0e-047e14706cc3. Error: External network 76879e07-c093-4a08-9664-c7aed800b723 is not reachable from subnet 6b0d50d5-4b43-44cd-9e4f-e2928acef8fa.  Therefore, cannot associate Port ce08c3c6-d611-4d3a-a77c-ec8b58c89d5e with a Floating IP.\nNeutron server returns request_ids: ['req-ba197fd1-8f1f-464a-8a4c-90c67c5c6c66']"}}
│ 
│   with openstack_compute_floatingip_associate_v2.lb_fip_assoc,
│   on main.tf line 115, in resource "openstack_compute_floatingip_associate_v2" "lb_fip_assoc":
│  115: resource "openstack_compute_floatingip_associate_v2" "lb_fip_assoc" {
│ 
╵
```

According to gpt I'm missing a router and router interface to my subnet. I checked the documentation and found this:


```bash
resource "openstack_networking_router_v2" "router_1" {
  name                = "my_router"
  external_network_id = "f67f0d72-0ddf-11e4-9d95-e1f29f417e2f"
}

resource "openstack_networking_router_interface_v2" "router_interface_1" {
  router_id = openstack_networking_router_v2.router_1.id
  subnet_id = openstack_networking_subnet_v2.subnet_1.id
}
```

So I used it as a base and updated it to align with my variables. Then I ran _terraform destroy_ and apply again. I got this output:

```bash
Apply complete! Resources: 18 added, 0 changed, 0 destroyed.

Outputs:

load_balancer_url = "http://194.47.171.230:8082"
loadbalancer_private_ip = "192.168.199.215"
loadbalancer_public_ip = "194.47.171.230"
webserver1_private_ip = "192.168.199.10"
webserver2_private_ip = "192.168.199.97"
```

I proceeded with following the next steps in the instructions.

**3:**

I ran this:

```bash
cd ../ansible
ansible-playbook site.yml
```

and got this error:

```bash
beasanssi@MacBook-Air-som-tillhor-Bea ansible % ansible-playbook site.yml
[WARNING]: Found both group and host with same name: loadbalancer
[WARNING]: Deprecation warnings can be disabled by setting `deprecation_warnings=False` in ansible.cfg.
[DEPRECATION WARNING]: community.general.yaml has been deprecated. The plugin has been superseded by the the option `result_format=yaml` in callback plugin ansible.builtin.default from ansible-core 2.13 onwards. This feature will be removed from collection 'community.general' version 12.0.0.

PLAY [Configure web servers] *************************************************************************************************************************************************************************************************************************************

TASK [Gathering Facts] *******************************************************************************************************************************************************************************************************************************************
[ERROR]: Task failed: Failed to connect to the host via ssh: Connection timed out during banner exchange
Connection to UNKNOWN port 65535 timed out

fatal: [webserver2]: UNREACHABLE! => changed=false 
  msg: |-
    Task failed: Failed to connect to the host via ssh: Connection timed out during banner exchange
    Connection to UNKNOWN port 65535 timed out
  unreachable: true
fatal: [webserver1]: UNREACHABLE! => changed=false 
  msg: |-
    Task failed: Failed to connect to the host via ssh: Connection timed out during banner exchange
    Connection to UNKNOWN port 65535 timed out
  unreachable: true

PLAY RECAP *******************************************************************************************************************************************************************************************************************************************************
webserver1                 : ok=0    changed=0    unreachable=1    failed=0    skipped=0    rescued=0    ignored=0   
webserver2                 : ok=0    changed=0    unreachable=1    failed=0    skipped=0    rescued=0    ignored=0   

```

I tried logging in to the servers using my keyfile and floating IP's, but it didn't work. I updated the default name for the loadbalanbcer to "lb" after gpt suggested it. I then tried destroy and build again. After that, running the playbook gave me the same error as before:

```bash
[WARNING]: Deprecation warnings can be disabled by setting `deprecation_warnings=False` in ansible.cfg.
[DEPRECATION WARNING]: community.general.yaml has been deprecated. The plugin has been superseded by the the option `result_format=yaml` in callback plugin ansible.builtin.default from ansible-core 2.13 onwards. This feature will be removed from collection 'community.general' version 12.0.0.

PLAY [Configure web servers] *************************************************************************************************************************************************************************************************************************************

TASK [Gathering Facts] *******************************************************************************************************************************************************************************************************************************************
[ERROR]: Task failed: Failed to connect to the host via ssh: Connection timed out during banner exchange
Connection to UNKNOWN port 65535 timed out

fatal: [webserver2]: UNREACHABLE! => changed=false 
  msg: |-
    Task failed: Failed to connect to the host via ssh: Connection timed out during banner exchange
    Connection to UNKNOWN port 65535 timed out
  unreachable: true
fatal: [webserver1]: UNREACHABLE! => changed=false 
  msg: |-
    Task failed: Failed to connect to the host via ssh: Connection timed out during banner exchange
    Connection to UNKNOWN port 65535 timed out
  unreachable: true

PLAY RECAP *******************************************************************************************************************************************************************************************************************************************************
webserver1                 : ok=0    changed=0    unreachable=1    failed=0    skipped=0    rescued=0    ignored=0   
webserver2                 : ok=0    changed=0    unreachable=1    failed=0    skipped=0    rescued=0    ignored=0   
```

**4:**

GPT suggested I'd use the port instead of UUID in the loadbalander resource, and the UUID in the web resources insted of port. It also said to test with "0.0.0.0/0" for the cidr for the LB SSH rule to see if that is the issue. I update them and ran destroy and apply again:

```bash
Apply complete! Resources: 0 added, 0 changed, 0 destroyed.

Outputs:

load_balancer_url = "http://194.47.171.240:8082"
loadbalancer_private_ip = "192.168.199.10"
loadbalancer_public_ip = "194.47.171.240"
webserver1_private_ip = "192.168.199.48"
webserver2_private_ip = "192.168.199.160"
```

Running the playbook was still not working.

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
