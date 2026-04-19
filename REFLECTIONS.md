# Reflections

## Issues

After setting up the project as instructed I first sourced my rc file since the instruction said to export OpenStack credentials. Then I set up the terraform variables copying the tfvars example to a new tfvar file and started updating the variables. I also created a gitignore to keep the variables safe. I then went on to the next step which was running __terraform init__, __terraform plan__ and __terraform apply__.

**1:**

I ran in to this error:

```bash
╷
│ Error: Unable to find flavor with name m1.small
│ 
│   with openstack_compute_instance_v2.web["webserver1"],
│   on main.tf line 62, in resource "openstack_compute_instance_v2" "web":
│   62: resource "openstack_compute_instance_v2" "web" {
│ 
╵
╷
│ Error: Unable to find flavor with name m1.small
│ 
│   with openstack_compute_instance_v2.web["webserver2"],
│   on main.tf line 62, in resource "openstack_compute_instance_v2" "web":
│   62: resource "openstack_compute_instance_v2" "web" {
│ 
╵
```

which means that the flavor set in the generated IaC is not available. I therfor ran __openstack flavor list__ after consulting GPT and chose a flavor randomly _(c8-r365-d80)_.

I then ran terraform apply again.

**2:**

Next issue:

```bash
╷
│ Error: Error trying to get network information from the Network API: Could not find any matching network for name private-net-claude-raw
│ 
│   with openstack_compute_instance_v2.web["webserver2"],
│   on main.tf line 62, in resource "openstack_compute_instance_v2" "web":
│   62: resource "openstack_compute_instance_v2" "web" {
│ 
╵
╷
│ Error: Error trying to get network information from the Network API: Could not find any matching network for name private-net-claude-raw
│ 
│   with openstack_compute_instance_v2.web["webserver1"],
│   on main.tf line 62, in resource "openstack_compute_instance_v2" "web":
│   62: resource "openstack_compute_instance_v2" "web" {
│ 
╵
```

After checking the configurations in main.tf I saw that there is no network resource. So I checked the documentation on registry.openstack.io and followed their guide, which said.

```bash
data "openstack_networking_network_v2" "network" {
  name = "tf_test_network"
}
```

I then ran apply again.

**3:**

Next issue:

```bash
│ Error: Error creating OpenStack server: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers], error message: {"badRequest": {"code": 400, "message": "Network ec2af08d-189e-42d1-b661-cb21b6beb134 requires a subnet in order to boot instances on."}}
│ 
│   with openstack_compute_instance_v2.web["webserver2"],
│   on main.tf line 66, in resource "openstack_compute_instance_v2" "web":
│   66: resource "openstack_compute_instance_v2" "web" {
│ 
╵
╷
│ Error: Error creating OpenStack server: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers], error message: {"badRequest": {"code": 400, "message": "Network ec2af08d-189e-42d1-b661-cb21b6beb134 requires a subnet in order to boot instances on."}}
```

The network seems to be in need of subnet according to the error message. I checked the documentation again, which said:

```bash
data "openstack_networking_subnet_v2" "subnet_1" {
  name = "subnet_1"
}
```

I added this to my resources and ran apply again. 

**4:**

I got a new issue then, I hadn't configured the subnet correctly

```bash
╷
│ Error: Your query returned no openstack_networking_subnet_v2. Please change your search criteria and try again.
│ 
│   with data.openstack_networking_subnet_v2.subnet,
│   on main.tf line 66, in data "openstack_networking_subnet_v2" "subnet":
│   66: data "openstack_networking_subnet_v2" "subnet" {
│ 
╵
```

After checking with gpt I added missing references to my subnet. And I was also using data instead of resource, which I shouldn't since I don't have an existing subnet. I followed the suggestion I got:

```bash
resource "openstack_networking_subnet_v2" "subnet" {
  name       = var.subnet_name
  network_id = openstack_networking_network_v2.network.id
  cidr       = var.subnet_cidr
  ip_version = 4
}
```

and ran apply again.

**5:**

```bash
╷
│ Error: Reference to undeclared input variable
│ 
│   on main.tf line 69, in resource "openstack_networking_subnet_v2" "subnet":
│   69:   cidr       = var.subnet_cidr
│ 
│ An input variable with the name "subnet_cidr" has not been declared. This variable can be declared with a variable "subnet_cidr" {} block.
╵
```

**6:**
Next issue I ran into:

```bash
╷
│ Error: Reference to undeclared input variable
│ 
│   on main.tf line 69, in resource "openstack_networking_subnet_v2" "subnet":
│   69:   cidr       = var.subnet_cidr
│ 
│ An input variable with the name "subnet_cidr" has not been declared. This variable can be declared with a variable "subnet_cidr" {} block.
╵
```

I was missing the cidr, so i searched and found in the documentations (https://registry.terraform.io/providers/terraform-provider-openstack/openstack/latest/docs/resources/networking_subnet_v2) that I should use it like this:

```bash
resource "openstack_networking_subnet_v2" "subnet_1" {
  network_id = openstack_networking_network_v2.network_1.id
  cidr       = "192.168.199.0/24"
}
```

so I added this to the variables and ran apply again.

**7:**

```bash
│ Error: Error creating OpenStack server: Request forbidden: [POST https://cumulus.lnu.se:8774/v2.1/servers], error message: {"forbidden": {"code": 403, "message": "Quota exceeded for ram: Requested 373760, but already used 2048 of 30720 ram"}}
│ 
│   with openstack_compute_instance_v2.web["webserver2"],
│   on main.tf line 73, in resource "openstack_compute_instance_v2" "web":
│   73: resource "openstack_compute_instance_v2" "web" {
│ 
╵
╷
│ Error: Error creating OpenStack server: Request forbidden: [POST https://cumulus.lnu.se:8774/v2.1/servers], error message: {"forbidden": {"code": 403, "message": "Quota exceeded for ram: Requested 373760, but already used 2048 of 30720 ram"}}
│ 
│   with openstack_compute_instance_v2.web["webserver1"],
│   on main.tf line 73, in resource "openstack_compute_instance_v2" "web":
│   73: resource "openstack_compute_instance_v2" "web" {
│ 
╵
```

I needed to run destroy first! Then I ran init, plan and apply again.

```bash
│ Error: Error creating OpenStack server: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers], error message: {"badRequest": {"code": 400, "message": "Network 37f02af7-f7bc-4915-a585-0bba40efa277 requires a subnet in order to boot instances on."}}
│ 
│   with openstack_compute_instance_v2.web["webserver1"],
│   on main.tf line 73, in resource "openstack_compute_instance_v2" "web":
│   73: resource "openstack_compute_instance_v2" "web" {
│ 
╵
╷
│ Error: Error creating OpenStack server: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers], error message: {"badRequest": {"code": 400, "message": "Network 37f02af7-f7bc-4915-a585-0bba40efa277 requires a subnet in order to boot instances on."}}
│ 
│   with openstack_compute_instance_v2.web["webserver2"],
│   on main.tf line 73, in resource "openstack_compute_instance_v2" "web":
│   73: resource "openstack_compute_instance_v2" "web" {
│ 
╵
```

After checking with GPT I found out that the subnet needs to be correctly connected to the network and instance. In the instance the network is referred to through name. But according to gpt it should be the networks ID. So it's better to use UUID instead. I updated this before destroying and applying.

**8:**

```bash
╷
│ Error: Error creating OpenStack server: Request forbidden: [POST https://cumulus.lnu.se:8774/v2.1/servers], error message: {"forbidden": {"code": 403, "message": "Quota exceeded for ram: Requested 373760, but already used 0 of 30720 ram"}}
│ 
│   with openstack_compute_instance_v2.web["webserver2"],
│   on main.tf line 73, in resource "openstack_compute_instance_v2" "web":
│   73: resource "openstack_compute_instance_v2" "web" {
│ 
╵
╷
│ Error: Error creating OpenStack server: Request forbidden: [POST https://cumulus.lnu.se:8774/v2.1/servers], error message: {"forbidden": {"code": 403, "message": "Quota exceeded for ram: Requested 373760, but already used 0 of 30720 ram"}}
│ 
│   with openstack_compute_instance_v2.web["webserver1"],
│   on main.tf line 73, in resource "openstack_compute_instance_v2" "web":
│   73: resource "openstack_compute_instance_v2" "web" {
│ 
```

The flavor I was using was to big, so I changed this to a smaller one and ran the commands again. The servers were successfully built!

```bash
Apply complete! Resources: 8 added, 0 changed, 0 destroyed.

Outputs:

instance_ips = {
  "webserver1" = "192.168.199.152"
  "webserver2" = "192.168.199.141"
}
inventory_file = "./../ansible/inventory.ini"
```

**9:**

I proceeded to continue with the next step in the instruction, which was running the playbook. I got this issue then:

```bash
beasanssi@MacBook-Air-som-tillhor-Bea ansible % ansible-playbook playbook.yml
[WARNING]: Deprecation warnings can be disabled by setting `deprecation_warnings=False` in ansible.cfg.
[DEPRECATION WARNING]: community.general.yaml has been deprecated. The plugin has been superseded by the the option `result_format=yaml` in callback plugin ansible.builtin.default from ansible-core 2.13 onwards. This feature will be removed from collection 'community.general' version 12.0.0.

PLAY [Configure web servers with nginx] ***************************************************************************************************************************************************************************************************************

TASK [Gathering Facts] ********************************************************************************************************************************************************************************************************************************
[ERROR]: Task failed: Failed to connect to the host via ssh: ssh: connect to host 192.168.199.152 port 22: Operation timed out

Task failed.

<<< caused by >>>

Failed to connect to the host via ssh: ssh: connect to host 192.168.199.152 port 22: Operation timed out

fatal: [webserver1]: UNREACHABLE! => changed=false 
  msg: 'Task failed: Failed to connect to the host via ssh: ssh: connect to host 192.168.199.152 port 22: Operation timed out'
  unreachable: true
[ERROR]: Task failed: Failed to connect to the host via ssh: ssh: connect to host 192.168.199.141 port 22: Operation timed out

Task failed.

<<< caused by >>>

Failed to connect to the host via ssh: ssh: connect to host 192.168.199.141 port 22: Operation timed out

fatal: [webserver2]: UNREACHABLE! => changed=false 
  msg: 'Task failed: Failed to connect to the host via ssh: ssh: connect to host 192.168.199.141 port 22: Operation timed out'
  unreachable: true

PLAY RECAP ********************************************************************************************************************************************************************************************************************************************
webserver1                 : ok=0    changed=0    unreachable=1    failed=0    skipped=0    rescued=0    ignored=0   
webserver2                 : ok=0    changed=0    unreachable=1    failed=0    skipped=0    rescued=0    ignored=0   

```

I asked gpt why this was not working and the answer was that I was lacking a router, floating ips and an external connection. Terraform had created servers in a private net, but since ansible was trying to reach it from my computer it didn't work. I found this in the documentation in registry.terraform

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

I added this to the resources and used the public networks id on OpenStack as external_network_id. as for the missing floating ip i found this in the documentation:

```bash
resource "openstack_networking_port_v2" "port_1" {
  network_id = "a5bbd213-e1d3-49b6-aed1-9df60ea94b9a"
}

resource "openstack_networking_floatingip_associate_v2" "fip_1" {
  floating_ip = "1.2.3.4"
  port_id     = openstack_networking_port_v2.port_1.id
}
```

so I added this aswell before tearing down terraform and building again. I also added this to the output to see if they are created or not along with the servers.

**10:**

```bash
╷
│ Error: Unable to get ID of openstack_networking_floatingip_associate_v2 floating_ip 1.2.3.4: there are no openstack_networking_floatingip_v2 with 1.2.3.4 IP
│ 
│   with openstack_networking_floatingip_associate_v2.fip_1,
│   on main.tf line 87, in resource "openstack_networking_floatingip_associate_v2" "fip_1":
│   87: resource "openstack_networking_floatingip_associate_v2" "fip_1" {
│ 
╵
beasanssi@MacBook-Air-som-tillhor-Bea terraform % 
```

Since I'm trying to create more than one server I need to update my configuations for the port and the web resources. Also the floating IP associate resource is hardcoded and unreachable. After checking with gpt I got the recommendation to use a variable for the webservers in the port resrource toghether _var.webservers_ instead of _var.router_name_. Also I needed to add security groups and fixed IP sections in the port so each webserver gets a port with the correct settings, like this:

```bash
  fixed_ip {
    subnet_id = openstack_networking_subnet_v2.subnet.id
  }
```

then I needed to add a floating ip resource, I only had the association. It should look like this according to the documentation

```bash
resource "openstack_networking_floatingip_v2" "floatip_1" {
  pool       = data.openstack_networking_network_v2.ext_network.name
  subnet_ids = data.openstack_networking_subnet_ids_v2.ext_subnets.ids
}
```

But gpt suggested I used for each instead of subnet_ids.

I  also needed to change the settings in the floating ip associate resource to for_each = var.webservers, since there are two being created and need one floating ip each. It needed to look something like this:

```bash
resource "openstack_networking_floatingip_associate_v2" "fip_1" {
  for_each = var.webservers
  floating_ip = openstack_networking_floatingip_v2.web_fip[each.key].address
  port_id     = openstack_networking_port_v2.web_port[each.key].id
}
```

I tried this and ran the commands again. The output looked like this:

```bash
Apply complete! Resources: 6 added, 0 changed, 1 destroyed.

Outputs:

floating_ips = {
  "webserver1" = "194.47.170.95"
  "webserver2" = "194.47.171.115"
}
instance_ips = {
  "webserver1" = "192.168.199.220"
  "webserver2" = "192.168.199.155"
}
inventory_file = "./../ansible/inventory.ini"
```
I proceeded with the next steps in the instructions.

**11:**

I ran in to the same problem, the playbook couldn't be run since it couldn't connect with SSH. So I asked gpt. It said that my VM should use the port instead of the network ID to connect it to the floating IP. So I updated the web resource. Also I needed to change my resource that generates the ansbible inventory file to use the floating IPs instead of the web instance. I changed this:

```bash
servers          = { for k, v in openstack_networking_floatingip_v2.web_fip : k => v.address }
```

to this:

```bash
servers = { for k, v in openstack_compute_instance_v2.web : k => v.access_ip_v4 }
```

and ran terraform destroy before trying to build again.

I got this output:

```bash
Apply complete! Resources: 16 added, 0 changed, 0 destroyed.

Outputs:

floating_ips = {
  "webserver1" = "194.47.170.81"
  "webserver2" = "194.47.170.32"
}
instance_ips = {
  "webserver1" = "192.168.199.161"
  "webserver2" = "192.168.199.158"
}
inventory_file = "./../ansible/inventory.ini"
```

I then proceeded with running the ansible playbook.

**12:**

I got the same issue when running the playbook. Apperantly I was missing secuity group ids in the port resource. So i added it and also removed it from the web instance resource. I then tried destroy and apply again.

I got this output:

```bash
Apply complete! Resources: 16 added, 0 changed, 0 destroyed.

Outputs:

floating_ips = {
  "webserver1" = "194.47.171.218"
  "webserver2" = "194.47.171.49"
}
instance_ips = {
  "webserver1" = "192.168.199.30"
  "webserver2" = "192.168.199.187"
}
inventory_file = "./../ansible/inventory.ini"
```

**13:**

```bash
[WARNING]: Deprecation warnings can be disabled by setting `deprecation_warnings=False` in ansible.cfg.
[DEPRECATION WARNING]: community.general.yaml has been deprecated. The plugin has been superseded by the the option `result_format=yaml` in callback plugin ansible.builtin.default from ansible-core 2.13 onwards. This feature will be removed from collection 'community.general' version 12.0.0.

PLAY [Configure web servers with nginx] *******************************************************************************************************************************************************************************************

TASK [Gathering Facts] ************************************************************************************************************************************************************************************************************
[ERROR]: Task failed: Failed to connect to the host via ssh: ssh: connect to host 194.47.171.218 port 22: Connection refused

Task failed.

<<< caused by >>>

Failed to connect to the host via ssh: ssh: connect to host 194.47.171.218 port 22: Connection refused

fatal: [webserver1]: UNREACHABLE! => changed=false 
  msg: 'Task failed: Failed to connect to the host via ssh: ssh: connect to host 194.47.171.218 port 22: Connection refused'
  unreachable: true
[WARNING]: Host 'webserver2' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
ok: [webserver2]

TASK [Update apt cache] ***********************************************************************************************************************************************************************************************************
changed: [webserver2]

TASK [Install nginx] **************************************************************************************************************************************************************************************************************
changed: [webserver2]

TASK [Deploy nginx site configuration (listen on port 80)] ************************************************************************************************************************************************************************
changed: [webserver2]

TASK [Deploy index.html identifying this server] **********************************************************************************************************************************************************************************
changed: [webserver2]

TASK [Ensure nginx is enabled and running] ****************************************************************************************************************************************************************************************
ok: [webserver2]

RUNNING HANDLER [Reload nginx] ****************************************************************************************************************************************************************************************************
changed: [webserver2]

PLAY RECAP ************************************************************************************************************************************************************************************************************************
webserver1                 : ok=0    changed=0    unreachable=1    failed=0    skipped=0    rescued=0    ignored=0   
webserver2                 : ok=7    changed=5    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0   
```

I tried logging in to the server using my private key and the webserver1s floating ip. I added the fingerprint and i got in. Then I proceeded to do the same thing with the other servers floating ip before running the playbook again.

The output:

```bash
beasanssi@MacBook-Air-som-tillhor-Bea ansible % ansible-playbook playbook.yml              
[WARNING]: Deprecation warnings can be disabled by setting `deprecation_warnings=False` in ansible.cfg.
[DEPRECATION WARNING]: community.general.yaml has been deprecated. The plugin has been superseded by the the option `result_format=yaml` in callback plugin ansible.builtin.default from ansible-core 2.13 onwards. This feature will be removed from collection 'community.general' version 12.0.0.

PLAY [Configure web servers with nginx] *******************************************************************************************************************************************************************************************

TASK [Gathering Facts] ************************************************************************************************************************************************************************************************************
[WARNING]: Host 'webserver2' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
ok: [webserver2]
[WARNING]: Host 'webserver1' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
ok: [webserver1]

TASK [Update apt cache] ***********************************************************************************************************************************************************************************************************
ok: [webserver2]
changed: [webserver1]

TASK [Install nginx] **************************************************************************************************************************************************************************************************************
ok: [webserver2]
changed: [webserver1]

TASK [Deploy nginx site configuration (listen on port 80)] ************************************************************************************************************************************************************************
ok: [webserver2]
changed: [webserver1]

TASK [Deploy index.html identifying this server] **********************************************************************************************************************************************************************************
ok: [webserver2]
changed: [webserver1]

TASK [Ensure nginx is enabled and running] ****************************************************************************************************************************************************************************************
ok: [webserver1]
ok: [webserver2]

RUNNING HANDLER [Reload nginx] ****************************************************************************************************************************************************************************************************
changed: [webserver1]

PLAY RECAP ************************************************************************************************************************************************************************************************************************
webserver1                 : ok=7    changed=5    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0   
webserver2                 : ok=6    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0   

```

Both IPs are reachable on the browser!
