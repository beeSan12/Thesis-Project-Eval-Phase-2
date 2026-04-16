# Reflections and considerations

## Issues

**1:**

After setting up the project according to the given structure with all the files suggested I went on to the next step, which was to run __terraform init__, __terraform plan__ and then __terraform apply__. When doing so I got this result:

```bash
╷
│ Error: Unable to find flavor with name m1.small
│ 
│   with openstack_compute_instance_v2.web_server,
│   on main.tf line 73, in resource "openstack_compute_instance_v2" "web_server":
│   73: resource "openstack_compute_instance_v2" "web_server" {
│ 
╵
```

The given flavor does not exist so I checked the list of flavors by runnin:

```bash
openstack flavor list
```

I then randomly chose a flavor and updated the variable before running the commands __terraform destroy__ and the once for setting up terraform again.

**2:**

After running the commands again I ran in to this issue:

```bash
╷
│ Error: Error trying to get network information from the Network API: Could not find any matching network for name private_rag_claude
│ 
│   with openstack_compute_instance_v2.web_server,
│   on main.tf line 73, in resource "openstack_compute_instance_v2" "web_server":
│   73: resource "openstack_compute_instance_v2" "web_server" {
│ 
╵
```

The generated IaC does not provide a resource for creating a network so that has to be added in main. I added this resource under _Compute Instance_ section and before the web server:

```bash
resource "openstack_networking_network_v2" "private_net" {
  name           = var.network_name
  admin_state_up = true
}
```

I then ran the commands again

**3:**

The next issue I ran into was:

```bash
╷
│ Error: Error creating OpenStack server: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers], error message: {"badRequest": {"code": 400, "message": "The requested availability zone is not available"}}
│ 
│   with openstack_compute_instance_v2.web_server,
│   on main.tf line 78, in resource "openstack_compute_instance_v2" "web_server":
│   78: resource "openstack_compute_instance_v2" "web_server" {
│ 
╵
```

I asked gpt why I got this error. It explained that the given availability zone was incorrect and suggested I ran __openstack availability zone list__ to see which ones I can use. I got this result back:

```bash
+-----------+-------------+
| Zone Name | Zone Status |
+-----------+-------------+
| Education | available   |
| nova      | available   |
| nova      | available   |
+-----------+-------------+
```

which means that nova should be correct but might be incorrectly formatted or spelled. So I checked and the name in the variables appeard to be correct. Gpt said that OpenStack warns about using this zone and refered to OpenStack Docs. I checked for my self to get more information and found this:

```bash
By default a host is part of a default availability zone even if it doesn’t belong to an aggregate. The name of this default availability zone can be configured using default_availability_zone config option.

 
Warning

The use of the default availability zone name in requests can be very error-prone. Since the user can see the list of availability zones, they have no way to know whether the default availability zone name (currently nova) is provided because a host belongs to an aggregate whose AZ metadata key is set to nova, or because there is at least one host not belonging to any aggregate. Consequently, it is highly recommended for users to never ever ask for booting an instance by specifying an explicit AZ named nova and for operators to never set the AZ metadata for an aggregate to nova. This can result is some problems due to the fact that the instance AZ information is explicitly attached to nova which could break further move operations when either the host is moved to another aggregate or when the user would like to migrate the instance.
```

I therefore chose to go with _Education_ instead.

**4:**

After running the commands again I got this error:

```bash
╷
│ Error: Error creating OpenStack server: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers], error message: {"badRequest": {"code": 400, "message": "Network eaea8b30-4db5-4ba4-a5cc-101c8a65b46b requires a subnet in order to boot instances on."}}
│ 
│   with openstack_compute_instance_v2.web_server,
│   on main.tf line 78, in resource "openstack_compute_instance_v2" "web_server":
│   78: resource "openstack_compute_instance_v2" "web_server" {
│ 
```

The generated IaC does not provide a subnet so I added this that I got as a suggestion from gpt:

```bash
resource "openstack_networking_subnet_v2" "private_subnet" {
  name       = var.subnet_name
  network_id = openstack_networking_network_v2.private_net.id
  cidr       = "192.168.10.0/24"
  ip_version = 4
}
```

I then ran the commands again.

**5:**

Next issue:

```bash
│ Error: Error creating OpenStack server: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers], error message: {"badRequest": {"code": 400, "message": "Network 001e1c86-c950-4b35-8d01-9c3fbb44df5c requires a subnet in order to boot instances on."}}
│ 
│   with openstack_compute_instance_v2.web_server,
│   on main.tf line 85, in resource "openstack_compute_instance_v2" "web_server":
│   85: resource "openstack_compute_instance_v2" "web_server" {
│ 
╵
```

After checking with gpt I it appears that the issue is still there because of how the network and subnet are linked. In this resource:

```bash
resource "openstack_compute_instance_v2" "web_server" {
  name              = var.instance_name
  image_name        = var.image_name
  flavor_name       = var.flavor_name
  key_pair          = var.ssh_key_name
  availability_zone = var.availability_zone

  security_groups = [
    openstack_networking_secgroup_v2.web_sg.name
  ]

  network {
    name = var.network_name
  }
}
```

The network is reffering to the network name and not the ID. So I tried using UUID instead of name:

```bash
uuid = openstack_networking_network_v2.private_net.id
```

and tried running the commands again.

**6:**

Next issue:

```bash

│ Error: Error creating openstack_compute_floatingip_associate_v2: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers/1be7ec8a-2948-47fe-a0b6-c09c6aff3eba/action], error message: {"badRequest": {"code": 400, "message": "Unable to associate floating IP 194.47.171.182 to fixed IP 192.168.10.15 for instance 1be7ec8a-2948-47fe-a0b6-c09c6aff3eba. Error: External network 76879e07-c093-4a08-9664-c7aed800b723 is not reachable from subnet 526533a7-ecb7-4e6b-9c8e-de318016434d.  Therefore, cannot associate Port d8a583b9-9c21-48d1-b8c2-b17517c0fa77 with a Floating IP.\nNeutron server returns request_ids: ['req-2ca4bd1f-db3b-4942-895c-f006bb47f8ae']"}}
│ 
│   with openstack_compute_floatingip_associate_v2.web_fip_assoc,
│   on main.tf line 104, in resource "openstack_compute_floatingip_associate_v2" "web_fip_assoc":
│  104: resource "openstack_compute_floatingip_associate_v2" "web_fip_assoc" {
│ 
╵
```

The issue seems to stem from not having a router with a gateway to the external network and an interface for the subnet. GPT suggests that I add this to the resources:

```bash
resource "openstack_networking_router_v2" "router" {
  name                = var.router_name
  external_network_id = var.external_network_id
}

resource "openstack_networking_router_interface_v2" "router_interface" {
  router_id = openstack_networking_router_v2.router.id
  subnet_id = openstack_networking_subnet_v2.private_subnet.id
}
```

and to add the external network id to the variables, which I can find on OpenStack. Since I'm using the public network as the external one I took that ID and added to the variables under the name __external_network_id__. I then tried running everything again.

```bash

Apply complete! Resources: 13 added, 0 changed, 0 destroyed.

Outputs:

floating_ip = "194.47.170.140"
instance_id = "a87c2f1f-857b-42b0-95db-ec97a040e125"
instance_name = "web_server_rag_claude"
security_group_id = "fdd01798-919c-415b-b51c-d525ab6bc6cc"
ssh_command = "ssh -i ~/.ssh/keyfile ubuntu@194.47.170.140"
web_url = "http://194.47.170.140"
```

The result was now that the WM was successfully created! So now I proceeded with the next step in the instructions.

## Result

I tested the SSH connectivity as the given instructions said and got this:

```bash
SSH is ready
```

On to the next step I ran the playbook using the generated inventory and got this result

```bash
beasanssi@MacBook-Air-som-tillhor-Bea ansible % ansible-playbook -i inventory.ini playbook.yml

PLAY [Configure web server with nginx] ********************************************************************************************************************************************************************

TASK [Gathering Facts] ************************************************************************************************************************************************************************************
[WARNING]: Host 'web-server' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
ok: [web-server]

TASK [Update apt cache (Debian/Ubuntu)] *******************************************************************************************************************************************************************
changed: [web-server]

TASK [Install nginx (Debian/Ubuntu)] **********************************************************************************************************************************************************************
changed: [web-server]

TASK [Install nginx (RedHat/CentOS)] **********************************************************************************************************************************************************************
skipping: [web-server]

TASK [Create document root directory] *********************************************************************************************************************************************************************
ok: [web-server]

TASK [Deploy static index.html] ***************************************************************************************************************************************************************************
changed: [web-server]

TASK [Deploy nginx default site configuration] ************************************************************************************************************************************************************
changed: [web-server]

TASK [Deploy nginx configuration (RedHat)] ****************************************************************************************************************************************************************
skipping: [web-server]

TASK [Enable and start nginx service] *********************************************************************************************************************************************************************
ok: [web-server]

RUNNING HANDLER [Reload nginx] ****************************************************************************************************************************************************************************
changed: [web-server]

PLAY RECAP ************************************************************************************************************************************************************************************************
web-server                 : ok=8    changed=5    unreachable=0    failed=0    skipped=2    rescued=0    ignored=0   

```

This showed that the playbook was ran successfully. So the next step was to try the ip using a browser. This worked, everything is up and running!

## Thoughts

This version of IaC went faster to get up and running, but had a more serious issue than the other two I tested (raw-gpt and rag-eval-gpt). It used the nova availability zone even though the documents ingested clearly warned about this. 
