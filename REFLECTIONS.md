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

To truly connect my instance to the network and the instance the network snippet in the instance resource needs to correctly point to the network id according to gpt. I therefor update this row to:

```bash
uuid        = openstack_networking_network_v2.network.id
```

Then I tried again, first with destroy, then fmt, validate, init, plan and lastly apply

**8:**

```bash
╷
│ Error: Error creating openstack_compute_floatingip_associate_v2: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers/578da01d-fd22-4711-a19f-ffa8613132c6/action], error message: {"badRequest": {"code": 400, "message": "Unable to associate floating IP 194.47.170.48 to fixed IP 192.168.10.20 for instance 578da01d-fd22-4711-a19f-ffa8613132c6. Error: External network 76879e07-c093-4a08-9664-c7aed800b723 is not reachable from subnet e84995e9-1b74-4ea8-b2b8-814ff5674487.  Therefore, cannot associate Port 91f81f10-cfe5-4ff4-b0dd-c739f3d24464 with a Floating IP.\nNeutron server returns request_ids: ['req-01bf0840-52f5-4f9f-9d3c-4e75f902557c']"}}
│ 
│   with openstack_compute_floatingip_associate_v2.web,
│   on main.tf line 92, in resource "openstack_compute_floatingip_associate_v2" "web":
│   92: resource "openstack_compute_floatingip_associate_v2" "web" {
│ 
╵
```

This error stems from not having a router, which is needed to connect the private subnet to the external net. I added this to the resources. Both a router and an interface to connect the router to the subnet.

```bash
resource "openstack_networking_router_v2" "router" {
  name                = var.router_name
  external_network_id = data.openstack_networking_network_v2.external.id
}

resource "openstack_networking_router_interface_v2" "router_interface" {
  router_id = openstack_networking_router_v2.router.id
  subnet_id = openstack_networking_subnet_v2.subnet.id
}
```

I also added the __external_network_id__ from the public network on OpenStack and a variable for the router name to the variables. Then I ran the commands again

```bash
Apply complete! Resources: 14 added, 0 changed, 0 destroyed.

Outputs:

ansible_inventory_file = "./inventory.ini"
floating_ip = "194.47.171.62"
generated_web_content_file = "./generated-index.html"
instance_id = "bb50b2a7-f7ed-405f-b131-a9cbd2ae26bd"
instance_name = "web_rag_eval"
```

The output showed that the IaC was created successfully! Next step was to run:

```bash
ansible-playbook -i inventory.ini playbook.yml
```

**9:**

When running ansible playbook the output looked like this:

```bash
beasanssi@MacBook-Air-som-tillhor-Bea openstack-webserver % ansible-playbook -i inventory.ini playbook.yml


PLAY [Configure OpenStack web server] *********************************************************************************************************************************************************************

TASK [Gathering Facts] ************************************************************************************************************************************************************************************
[ERROR]: Task failed: Failed to connect to the host via ssh: ssh: connect to host 194.47.171.62 port 22: Operation timed out
fatal: [194.47.171.62]: UNREACHABLE! => {"changed": false, "msg": "Task failed: Failed to connect to the host via ssh: ssh: connect to host 194.47.171.62 port 22: Operation timed out", "unreachable": true}

PLAY RECAP ************************************************************************************************************************************************************************************************
194.47.171.62              : ok=0    changed=0    unreachable=1    failed=0    skipped=0    rescued=0    ignored=0   
```

The ip cannot be reached, because the remote_ip_prefix was set to __ssh_allowed_cidr__ which restricts SHH to only one trusted IP (explained in the instructions). I therefore switched it to __http_allowed_cidr__ which enables the site to be reachable from anywhere. I ran the commands again, first destroying and then building. 

```bash
Apply complete! Resources: 14 added, 0 changed, 0 destroyed.

Outputs:

ansible_inventory_file = "./inventory.ini"
floating_ip = "194.47.171.193"
generated_web_content_file = "./generated-index.html"
instance_id = "afcb610a-1ef2-446c-b195-145d506330d2"
instance_name = "web_rag_eval"
```

**10:**

I then ran the playbook again and got this error:

```bash
easanssi@MacBook-Air-som-tillhor-Bea openstack-webserver % ansible-playbook -i inventory.ini playbook.yml


PLAY [Configure OpenStack web server] *********************************************************************************************************************************************************************

TASK [Gathering Facts] ************************************************************************************************************************************************************************************
[WARNING]: Host '194.47.171.193' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
ok: [194.47.171.193]

TASK [Wait for SSH to become available] *******************************************************************************************************************************************************************
ok: [194.47.171.193]

TASK [Install nginx using the system package manager] *****************************************************************************************************************************************************
[ERROR]: Task failed: Module failed: '/usr/bin/apt-get -y -o "Dpkg::Options::=--force-confdef" -o "Dpkg::Options::=--force-confold" -o DPkg::Lock::Timeout=60       install 'nginx=1.24.0-2ubuntu7.3'' failed: E: Failed to fetch http://security.ubuntu.com/ubuntu/pool/main/n/nginx/nginx-common_1.24.0-2ubuntu7.3_all.deb  404  Not Found [IP: 185.125.190.82 80]
E: Failed to fetch http://security.ubuntu.com/ubuntu/pool/main/n/nginx/nginx_1.24.0-2ubuntu7.3_amd64.deb  404  Not Found [IP: 185.125.190.82 80]
E: Unable to fetch some archives, maybe run apt-get update or try with --fix-missing?

Origin: /Users/beasanssi/Desktop/thesis-project-eval-phase-2/openstack-webserver/playbook.yml:21:7

19         timeout: 300
20
21     - name: Install nginx using the system package manager
         ^ column 7

fatal: [194.47.171.193]: FAILED! => {"cache_update_time": 1754398824, "cache_updated": false, "changed": false, "msg": "'/usr/bin/apt-get -y -o \"Dpkg::Options::=--force-confdef\" -o \"Dpkg::Options::=--force-confold\" -o DPkg::Lock::Timeout=60       install 'nginx=1.24.0-2ubuntu7.3'' failed: E: Failed to fetch http://security.ubuntu.com/ubuntu/pool/main/n/nginx/nginx-common_1.24.0-2ubuntu7.3_all.deb  404  Not Found [IP: 185.125.190.82 80]\nE: Failed to fetch http://security.ubuntu.com/ubuntu/pool/main/n/nginx/nginx_1.24.0-2ubuntu7.3_amd64.deb  404  Not Found [IP: 185.125.190.82 80]\nE: Unable to fetch some archives, maybe run apt-get update or try with --fix-missing?\n", "rc": 100, "stderr": "E: Failed to fetch http://security.ubuntu.com/ubuntu/pool/main/n/nginx/nginx-common_1.24.0-2ubuntu7.3_all.deb  404  Not Found [IP: 185.125.190.82 80]\nE: Failed to fetch http://security.ubuntu.com/ubuntu/pool/main/n/nginx/nginx_1.24.0-2ubuntu7.3_amd64.deb  404  Not Found [IP: 185.125.190.82 80]\nE: Unable to fetch some archives, maybe run apt-get update or try with --fix-missing?\n", "stderr_lines": ["E: Failed to fetch http://security.ubuntu.com/ubuntu/pool/main/n/nginx/nginx-common_1.24.0-2ubuntu7.3_all.deb  404  Not Found [IP: 185.125.190.82 80]", "E: Failed to fetch http://security.ubuntu.com/ubuntu/pool/main/n/nginx/nginx_1.24.0-2ubuntu7.3_amd64.deb  404  Not Found [IP: 185.125.190.82 80]", "E: Unable to fetch some archives, maybe run apt-get update or try with --fix-missing?"], "stdout": "Reading package lists...\nBuilding dependency tree...\nReading state information...\nThe following additional packages will be installed:\n  nginx-common\nSuggested packages:\n  fcgiwrap nginx-doc ssl-cert\nThe following NEW packages will be installed:\n  nginx nginx-common\n0 upgraded, 2 newly installed, 0 to remove and 0 not upgraded.\nNeed to get 551 kB of archives.\nAfter this operation, 1596 kB of additional disk space will be used.\nErr:1 http://security.ubuntu.com/ubuntu noble-security/main amd64 nginx-common all 1.24.0-2ubuntu7.3\n  404  Not Found [IP: 185.125.190.82 80]\nErr:2 http://security.ubuntu.com/ubuntu noble-security/main amd64 nginx amd64 1.24.0-2ubuntu7.3\n  404  Not Found [IP: 185.125.190.82 80]\n", "stdout_lines": ["Reading package lists...", "Building dependency tree...", "Reading state information...", "The following additional packages will be installed:", "  nginx-common", "Suggested packages:", "  fcgiwrap nginx-doc ssl-cert", "The following NEW packages will be installed:", "  nginx nginx-common", "0 upgraded, 2 newly installed, 0 to remove and 0 not upgraded.", "Need to get 551 kB of archives.", "After this operation, 1596 kB of additional disk space will be used.", "Err:1 http://security.ubuntu.com/ubuntu noble-security/main amd64 nginx-common all 1.24.0-2ubuntu7.3", "  404  Not Found [IP: 185.125.190.82 80]", "Err:2 http://security.ubuntu.com/ubuntu noble-security/main amd64 nginx amd64 1.24.0-2ubuntu7.3", "  404  Not Found [IP: 185.125.190.82 80]"]}

PLAY RECAP ************************************************************************************************************************************************************************************************
194.47.171.193             : ok=2    changed=0    unreachable=0    failed=1    skipped=0    rescued=0    ignored=0   
```

The nginx version being installed is deprecated so the playbook needs a apt update to use the correct version of nginx to install so i added this befor the install task:

```bash
- name: Update apt package cache
      ansible.builtin.apt:
        update_cache: true
        cache_valid_time: 3600
```

I then got this output:

```bash
beasanssi@MacBook-Air-som-tillhor-Bea openstack-webserver % ansible-playbook -i inventory.ini playbook.yml


PLAY [Configure OpenStack web server] *********************************************************************************************************************************************************************

TASK [Gathering Facts] ************************************************************************************************************************************************************************************
[WARNING]: Host '194.47.171.193' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
ok: [194.47.171.193]

TASK [Wait for SSH to become available] *******************************************************************************************************************************************************************
ok: [194.47.171.193]

TASK [Update apt package cache] ***************************************************************************************************************************************************************************
changed: [194.47.171.193]

TASK [Install nginx using the system package manager] *****************************************************************************************************************************************************
changed: [194.47.171.193]

TASK [Ensure web root directory exists] *******************************************************************************************************************************************************************
ok: [194.47.171.193]

TASK [Deploy static HTML page] ****************************************************************************************************************************************************************************
changed: [194.47.171.193]

TASK [Ensure nginx service is enabled and started] ********************************************************************************************************************************************************
ok: [194.47.171.193]

PLAY RECAP ************************************************************************************************************************************************************************************************
194.47.171.193             : ok=7    changed=3    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0   

beasanssi@MacBook-Air-som-tillhor-Bea openstack-webserver % 
```

When now trying this ip on the web i correctly get the html page!
