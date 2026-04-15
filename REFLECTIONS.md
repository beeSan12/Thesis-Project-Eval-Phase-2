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

**8:**

A new error appeard now:

```bash
╷
│ Error: Error creating openstack_compute_floatingip_associate_v2: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers/a761a284-1176-4393-932e-e0bd1058c103/action], error message: {"badRequest": {"code": 400, "message": "Unable to associate floating IP 194.47.171.15 to fixed IP 192.168.1.245 for instance a761a284-1176-4393-932e-e0bd1058c103. Error: External network 76879e07-c093-4a08-9664-c7aed800b723 is not reachable from subnet 9c4caaf8-77f2-4df1-981c-f5581c9c7c1b.  Therefore, cannot associate Port 4c6b6a6a-33f4-4ad4-9977-f933ff8fb0ca with a Floating IP.\nNeutron server returns request_ids: ['req-8417dbc6-6a70-4ec5-b592-a0e319c93803']"}}
│ 
│   with openstack_compute_floatingip_associate_v2.web_fip_assoc,
│   on main.tf line 58, in resource "openstack_compute_floatingip_associate_v2" "web_fip_assoc":
│   58: resource "openstack_compute_floatingip_associate_v2" "web_fip_assoc" {
│ 
╵
```

This error seems to be connected to the fact that the generated IaC does not create a router instance, so the subnet cannot connect to the external network. So I added this.

**9:**

I then got an error sayin that

```bash
╷
│ Error: Unsupported attribute
│ 
│   on main.tf line 16, in resource "openstack_networking_router_v2" "router":
│   16:   external_network_id = var.external_network_name.id
│     ├────────────────
│     │ var.external_network_name is a string
│ 
│ Can't access attributes on a primitive-typed value (string).
```

I therefore logged in on OpenStack and retrieved the id from the public network and added it in terrafrom.tfvars and tryied again.


```bash
Apply complete! Resources: 11 added, 0 changed, 0 destroyed.

Outputs:

ansible_inventory_file = "../ansible/inventory.ini"
instance_name = "web-01"
web_floating_ip = "194.47.171.226"
```

I then ran the command _ansible-playbook playbook.yml_ from the ansible directory and got this error:

```bash
beasanssi@MacBook-Air-som-tillhor-Bea ansible % ansible-playbook playbook.yml


PLAY [Configure web server] *****************************************************************************************************************************************************

TASK [Gathering Facts] **********************************************************************************************************************************************************
ok: [194.47.171.226]

TASK [Install nginx] ************************************************************************************************************************************************************
[ERROR]: Task failed: Module failed: '/usr/bin/apt-get -y -o "Dpkg::Options::=--force-confdef" -o "Dpkg::Options::=--force-confold" -o DPkg::Lock::Timeout=60       install 'nginx=1.24.0-2ubuntu7.3'' failed: E: Failed to fetch http://security.ubuntu.com/ubuntu/pool/main/n/nginx/nginx-common_1.24.0-2ubuntu7.3_all.deb  404  Not Found [IP: 91.189.91.81 80]
E: Failed to fetch http://security.ubuntu.com/ubuntu/pool/main/n/nginx/nginx_1.24.0-2ubuntu7.3_amd64.deb  404  Not Found [IP: 91.189.91.81 80]
E: Unable to fetch some archives, maybe run apt-get update or try with --fix-missing?

Origin: /Users/beasanssi/Desktop/thesis-project-eval-phase-2/project/ansible/playbook.yml:26:7

24
25   tasks:
26     - name: Install nginx
         ^ column 7

fatal: [194.47.171.226]: FAILED! => {"cache_update_time": 1754398824, "cache_updated": false, "changed": false, "msg": "'/usr/bin/apt-get -y -o \"Dpkg::Options::=--force-confdef\" -o \"Dpkg::Options::=--force-confold\" -o DPkg::Lock::Timeout=60       install 'nginx=1.24.0-2ubuntu7.3'' failed: E: Failed to fetch http://security.ubuntu.com/ubuntu/pool/main/n/nginx/nginx-common_1.24.0-2ubuntu7.3_all.deb  404  Not Found [IP: 91.189.91.81 80]\nE: Failed to fetch http://security.ubuntu.com/ubuntu/pool/main/n/nginx/nginx_1.24.0-2ubuntu7.3_amd64.deb  404  Not Found [IP: 91.189.91.81 80]\nE: Unable to fetch some archives, maybe run apt-get update or try with --fix-missing?\n", "rc": 100, "stderr": "E: Failed to fetch http://security.ubuntu.com/ubuntu/pool/main/n/nginx/nginx-common_1.24.0-2ubuntu7.3_all.deb  404  Not Found [IP: 91.189.91.81 80]\nE: Failed to fetch http://security.ubuntu.com/ubuntu/pool/main/n/nginx/nginx_1.24.0-2ubuntu7.3_amd64.deb  404  Not Found [IP: 91.189.91.81 80]\nE: Unable to fetch some archives, maybe run apt-get update or try with --fix-missing?\n", "stderr_lines": ["E: Failed to fetch http://security.ubuntu.com/ubuntu/pool/main/n/nginx/nginx-common_1.24.0-2ubuntu7.3_all.deb  404  Not Found [IP: 91.189.91.81 80]", "E: Failed to fetch http://security.ubuntu.com/ubuntu/pool/main/n/nginx/nginx_1.24.0-2ubuntu7.3_amd64.deb  404  Not Found [IP: 91.189.91.81 80]", "E: Unable to fetch some archives, maybe run apt-get update or try with --fix-missing?"], "stdout": "Reading package lists...\nBuilding dependency tree...\nReading state information...\nThe following additional packages will be installed:\n  nginx-common\nSuggested packages:\n  fcgiwrap nginx-doc ssl-cert\nThe following NEW packages will be installed:\n  nginx nginx-common\n0 upgraded, 2 newly installed, 0 to remove and 0 not upgraded.\nNeed to get 551 kB of archives.\nAfter this operation, 1596 kB of additional disk space will be used.\nErr:1 http://security.ubuntu.com/ubuntu noble-security/main amd64 nginx-common all 1.24.0-2ubuntu7.3\n  404  Not Found [IP: 91.189.91.81 80]\nErr:2 http://security.ubuntu.com/ubuntu noble-security/main amd64 nginx amd64 1.24.0-2ubuntu7.3\n  404  Not Found [IP: 91.189.91.81 80]\n", "stdout_lines": ["Reading package lists...", "Building dependency tree...", "Reading state information...", "The following additional packages will be installed:", "  nginx-common", "Suggested packages:", "  fcgiwrap nginx-doc ssl-cert", "The following NEW packages will be installed:", "  nginx nginx-common", "0 upgraded, 2 newly installed, 0 to remove and 0 not upgraded.", "Need to get 551 kB of archives.", "After this operation, 1596 kB of additional disk space will be used.", "Err:1 http://security.ubuntu.com/ubuntu noble-security/main amd64 nginx-common all 1.24.0-2ubuntu7.3", "  404  Not Found [IP: 91.189.91.81 80]", "Err:2 http://security.ubuntu.com/ubuntu noble-security/main amd64 nginx amd64 1.24.0-2ubuntu7.3", "  404  Not Found [IP: 91.189.91.81 80]"]}

PLAY RECAP **********************************************************************************************************************************************************************
194.47.171.226             : ok=1    changed=0    unreachable=0    failed=1    skipped=0    rescued=0    ignored=0   
```

I got the suggestion from gpt that I needed to update apt since the playbook is trying to install a version of nginx that does not work. So I added this to the playbook, befor it runs _Install nginx_ task:

```bash
- name: Update apt cache
      ansible.builtin.apt:
        update_cache: true
        cache_valid_time: 3600
```

and ran the playbook command again. Now the result is:

```bash:
beasanssi@MacBook-Air-som-tillhor-Bea ansible % ansible-playbook playbook.yml


PLAY [Configure web server] *****************************************************************************************************************************************************

TASK [Gathering Facts] **********************************************************************************************************************************************************
ok: [194.47.171.226]

TASK [Update apt cache] *********************************************************************************************************************************************************
changed: [194.47.171.226]

TASK [Install nginx] ************************************************************************************************************************************************************
changed: [194.47.171.226]

TASK [Ensure web root exists] ***************************************************************************************************************************************************
ok: [194.47.171.226]

TASK [Deploy static index.html] *************************************************************************************************************************************************
changed: [194.47.171.226]

TASK [Ensure nginx is enabled and running] **************************************************************************************************************************************
ok: [194.47.171.226]

PLAY RECAP **********************************************************************************************************************************************************************
194.47.171.226             : ok=6    changed=3    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0   

```

I kept following the given instructions and ran _curl http://194.47.171.226_ (the generated floating ip) and recieved:

```bash
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>OpenStack Web Server</title>
</head>
<body>
  <h1>Deployment successful</h1>
  <p>This page was deployed with Terraform and Ansible.</p>
</body>
</html>
```

When trying on the web it worked!
