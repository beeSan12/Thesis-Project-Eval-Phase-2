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

This appears to be connected to how the network is referred to in the webservers resource. I tried reading in the OpenStack documentation for terraform and found that I should be using the UUID instead of name. uses name but should be using ID as the error message shows. So I used this as suggested from GPT:

```bash
uuid = openstack_networking_network_v2.private_net.id
```

and then tried running the commands again. The result was:

```bash

Apply complete! Resources: 10 added, 0 changed, 0 destroyed.

Outputs:

inventory_file = "./../ansible/inventory.ini"
server_ips = {
  "webserver1" = "192.168.10.101"
  "webserver2" = "192.168.10.24"
}
```

I proceeded with the next step in the instructions, which was running:

```bash
ansible-playbook -i inventory.ini site.yml
```

**5:**

When running the playbook I ran in to this issue:

```bash
beasanssi@MacBook-Air-som-tillhor-Bea ansible % ansible-playbook -i inventory.ini site.yml

PLAY [Configure web servers] ******************************************************************************************************************************************************************************

TASK [Gathering Facts] ************************************************************************************************************************************************************************************
[ERROR]: Task failed: Failed to connect to the host via ssh: ssh: connect to host 192.168.10.101 port 22: Operation timed out
fatal: [webserver1]: UNREACHABLE! => {"changed": false, "msg": "Task failed: Failed to connect to the host via ssh: ssh: connect to host 192.168.10.101 port 22: Operation timed out", "unreachable": true}
[ERROR]: Task failed: Failed to connect to the host via ssh: ssh: connect to host 192.168.10.24 port 22: Operation timed out
fatal: [webserver2]: UNREACHABLE! => {"changed": false, "msg": "Task failed: Failed to connect to the host via ssh: ssh: connect to host 192.168.10.24 port 22: Operation timed out", "unreachable": true}

PLAY RECAP ************************************************************************************************************************************************************************************************
webserver1                 : ok=0    changed=0    unreachable=1    failed=0    skipped=0    rescued=0    ignored=0   
webserver2                 : ok=0    changed=0    unreachable=1    failed=0    skipped=0    rescued=0    ignored=0   
```

I tried trubbleshooting why this was happening. I discussed it with GPT and checked ping:

```bash
ping 192.168.10.101

ping 192.168.10.24
```

But nothing happended, it just said _Request timeout for icmp_seq 0_. I tried to login to the server running

```bash
ssh -i ~/.ssh/keyfile ubuntu@192.168.10.101
```

But it errored out. I tried sourcing my rc file again, i tried debugging with:

```bash
ssh -vvv -o ConnectTimeout=5 -i ~/.ssh/keyfile ubuntu@192.168.10.101
```

and got this back:

```bash
debug1: OpenSSH_10.2p1, LibreSSL 3.3.6
debug3: Running on Darwin 25.3.0 Darwin Kernel Version 25.3.0: Wed Jan 28 20:56:34 PST 2026; root:xnu-12377.91.3~2/RELEASE_ARM64_T8112 arm64
debug3: Started with: ssh -vvv -o ConnectTimeout=5 -i /Users/beasanssi/.ssh/keyfile ubuntu@192.168.10.101
debug1: Reading configuration data /Users/beasanssi/.ssh/config
debug1: Reading configuration data /etc/ssh/ssh_config
debug1: /etc/ssh/ssh_config line 21: include /etc/ssh/ssh_config.d/* matched no files
debug1: /etc/ssh/ssh_config line 54: Applying options for *
debug2: resolve_canonicalize: hostname 192.168.10.101 is address
debug3: expanded UserKnownHostsFile '~/.ssh/known_hosts' -> '/Users/beasanssi/.ssh/known_hosts'
debug3: expanded UserKnownHostsFile '~/.ssh/known_hosts2' -> '/Users/beasanssi/.ssh/known_hosts2'
debug1: Authenticator provider $SSH_SK_PROVIDER did not resolve; disabling
debug3: channel_clear_timeouts: clearing
debug3: ssh_connect_direct: entering
debug1: Connecting to 192.168.10.101 [192.168.10.101] port 22.
debug3: set_sock_tos: set socket 3 IP_TOS 0xb8
debug2: fd 3 setting O_NONBLOCK
debug1: connect to address 192.168.10.101 port 22: Operation timed out
ssh: connect to host 192.168.10.101 port 22: Operation timed out
```

After going through the configuration of the resources I discovered that there is no router present, which means that nothing is getting connected to the external network and no floating ip's are being created. I checked the documentation on _registry.terraform.io_ and used the example from ther to use as a guide, and added it with my variables and names:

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

as the external_network_id I used the id from the public network, which I found on OpenStack and added it to the variables. I then destroyed and built terraform again.

**6:**

```bash
╷
│ Error: Error creating OpenStack server: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers], error message: {"badRequest": {"code": 400, "message": "Network 4a4c7881-6f87-4292-9abc-6f25324f6735 requires a subnet in order to boot instances on."}}
│ 
│   with openstack_compute_instance_v2.webservers["webserver2"],
│   on main.tf line 60, in resource "openstack_compute_instance_v2" "webservers":
│   60: resource "openstack_compute_instance_v2" "webservers" {
│ 
╵
╷
│ Error: Error creating OpenStack server: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers], error message: {"badRequest": {"code": 400, "message": "Network 4a4c7881-6f87-4292-9abc-6f25324f6735 requires a subnet in order to boot instances on."}}
│ 
│   with openstack_compute_instance_v2.webservers["webserver1"],
│   on main.tf line 60, in resource "openstack_compute_instance_v2" "webservers":
│   60: resource "openstack_compute_instance_v2" "webservers" {
│ 
```

I tried simply moving the router resources to under the webservers but that didn't help I asked gpt what it could be. The response was that the webservers are only dependent on the network and not the subnet. So it suggested I simply added this to the webservers resources under the network:

```bash
depends_on = [
    openstack_networking_subnet_v2.private_subnet
  ]
```

I did so and tried running the commands again and got this:

```bash
Apply complete! Resources: 12 added, 0 changed, 0 destroyed.

Outputs:

inventory_file = "./../ansible/inventory.ini"
server_ips = {
  "webserver1" = "192.168.10.9"
  "webserver2" = "192.168.10.194"
}
```

I then tried the next step which was running the playbook.

**7:**

```bash
beasanssi@MacBook-Air-som-tillhor-Bea ansible % ansible-playbook -i inventory.ini site.yml

PLAY [Configure web servers] ******************************************************************************************************************************************************************************

TASK [Gathering Facts] ************************************************************************************************************************************************************************************
[ERROR]: Task failed: Failed to connect to the host via ssh: ssh: connect to host 192.168.10.9 port 22: Operation timed out
fatal: [webserver1]: UNREACHABLE! => {"changed": false, "msg": "Task failed: Failed to connect to the host via ssh: ssh: connect to host 192.168.10.9 port 22: Operation timed out", "unreachable": true}
[ERROR]: Task failed: Failed to connect to the host via ssh: ssh: connect to host 192.168.10.194 port 22: Operation timed out
fatal: [webserver2]: UNREACHABLE! => {"changed": false, "msg": "Task failed: Failed to connect to the host via ssh: ssh: connect to host 192.168.10.194 port 22: Operation timed out", "unreachable": true}

PLAY RECAP ************************************************************************************************************************************************************************************************
webserver1                 : ok=0    changed=0    unreachable=1    failed=0    skipped=0    rescued=0    ignored=0   
webserver2                 : ok=0    changed=0    unreachable=1    failed=0    skipped=0    rescued=0    ignored=0   

```

The configurations I had made still gave me this error. After consulting gpt I got the answer that I was missing a floating ip. So i checked the documentation again on registry.terraform.io and added this to my resources:

```bash
resource "openstack_networking_port_v2" "port_1" {
  network_id = "a5bbd213-e1d3-49b6-aed1-9df60ea94b9a"
}

resource "openstack_networking_floatingip_associate_v2" "fip_1" {
  floating_ip = "1.2.3.4"
  port_id     = openstack_networking_port_v2.port_1.id
}
```

but then after reading more about it I realized I should add a floating ip for each server. I therefore tried this instead, with some guidence form gpt:

```bash
resource "openstack_networking_floatingip_v2" "webservers" {
  for_each = var.servers
  pool     = var.external_network_name
}

resource "openstack_compute_floatingip_associate_v2" "web_fip_association" {
  for_each    = var.servers
  floating_ip = openstack_networking_floatingip_v2.webservers[each.key].address
  instance_id = openstack_compute_instance_v2.webservers[each.key].id
}
```

I also added an output for the floating ips to see that they have been created. The output was then:

```bash
Apply complete! Resources: 16 added, 0 changed, 0 destroyed.

Outputs:

floating_ips = {
  "webserver1" = "194.47.171.193"
  "webserver2" = "194.47.171.83"
}
inventory_file = "./../ansible/inventory.ini"
server_ips = {
  "webserver1" = "192.168.10.172"
  "webserver2" = "192.168.10.188"
}
```

**8:**

I then tried running the ansible playbook again and got this error again:

```bash
beasanssi@MacBook-Air-som-tillhor-Bea ansible % ansible-playbook -i inventory.ini site.yml

PLAY [Configure web servers] ******************************************************************************************************************************************************************************

TASK [Gathering Facts] ************************************************************************************************************************************************************************************
[ERROR]: Task failed: Failed to connect to the host via ssh: ssh: connect to host 192.168.10.172 port 22: Operation timed out
fatal: [webserver1]: UNREACHABLE! => {"changed": false, "msg": "Task failed: Failed to connect to the host via ssh: ssh: connect to host 192.168.10.172 port 22: Operation timed out", "unreachable": true}
[ERROR]: Task failed: Failed to connect to the host via ssh: ssh: connect to host 192.168.10.188 port 22: Operation timed out
fatal: [webserver2]: UNREACHABLE! => {"changed": false, "msg": "Task failed: Failed to connect to the host via ssh: ssh: connect to host 192.168.10.188 port 22: Operation timed out", "unreachable": true}

PLAY RECAP ************************************************************************************************************************************************************************************************
webserver1                 : ok=0    changed=0    unreachable=1    failed=0    skipped=0    rescued=0    ignored=0   
webserver2                 : ok=0    changed=0    unreachable=1    failed=0    skipped=0    rescued=0    ignored=0   

beasanssi@MacBook-Air-som-tillhor-Bea ansible % 
```

the playbook was still using the private ips instead of floatingips so it needed to be updated. So in the resource for creating ansible inventory file i changed the ip to use 

```bash
 ip           = openstack_networking_floatingip_v2.webservers[name].address
```

instead of

```bash
ip = instance.access_ip_v4 != "" ? instance.access_ip_v4 : instance.network[0].fixed_ip_v4
```

Then I ran the commands again and ran the playbook

**9:**

I got the same error as before and tried logging in to the server with the floating IPs and added the fingerprints and that worked. I therfore ran the playbook again

```bash
beasanssi@MacBook-Air-som-tillhor-Bea ansible % ansible-playbook -i inventory.ini site.yml 

PLAY [Configure web servers] ******************************************************************************************************************************************************************************

TASK [Gathering Facts] ************************************************************************************************************************************************************************************
ok: [webserver1]
ok: [webserver2]

TASK [Install nginx] **************************************************************************************************************************************************************************************
[ERROR]: Task failed: Module failed: '/usr/bin/apt-get -y -o "Dpkg::Options::=--force-confdef" -o "Dpkg::Options::=--force-confold" -o DPkg::Lock::Timeout=60       install 'nginx=1.24.0-2ubuntu7.3'' failed: E: Failed to fetch http://security.ubuntu.com/ubuntu/pool/main/n/nginx/nginx-common_1.24.0-2ubuntu7.3_all.deb  404  Not Found [IP: 91.189.91.82 80]
E: Failed to fetch http://security.ubuntu.com/ubuntu/pool/main/n/nginx/nginx_1.24.0-2ubuntu7.3_amd64.deb  404  Not Found [IP: 91.189.91.82 80]
E: Unable to fetch some archives, maybe run apt-get update or try with --fix-missing?

Origin: /Users/beasanssi/Desktop/thesis-project-eval-phase-2/ansible/site.yml:7:7

5
6   tasks:
7     - name: Install nginx
        ^ column 7

fatal: [webserver2]: FAILED! => {"cache_update_time": 1754398824, "cache_updated": false, "changed": false, "msg": "'/usr/bin/apt-get -y -o \"Dpkg::Options::=--force-confdef\" -o \"Dpkg::Options::=--force-confold\" -o DPkg::Lock::Timeout=60       install 'nginx=1.24.0-2ubuntu7.3'' failed: E: Failed to fetch http://security.ubuntu.com/ubuntu/pool/main/n/nginx/nginx-common_1.24.0-2ubuntu7.3_all.deb  404  Not Found [IP: 91.189.91.82 80]\nE: Failed to fetch http://security.ubuntu.com/ubuntu/pool/main/n/nginx/nginx_1.24.0-2ubuntu7.3_amd64.deb  404  Not Found [IP: 91.189.91.82 80]\nE: Unable to fetch some archives, maybe run apt-get update or try with --fix-missing?\n", "rc": 100, "stderr": "E: Failed to fetch http://security.ubuntu.com/ubuntu/pool/main/n/nginx/nginx-common_1.24.0-2ubuntu7.3_all.deb  404  Not Found [IP: 91.189.91.82 80]\nE: Failed to fetch http://security.ubuntu.com/ubuntu/pool/main/n/nginx/nginx_1.24.0-2ubuntu7.3_amd64.deb  404  Not Found [IP: 91.189.91.82 80]\nE: Unable to fetch some archives, maybe run apt-get update or try with --fix-missing?\n", "stderr_lines": ["E: Failed to fetch http://security.ubuntu.com/ubuntu/pool/main/n/nginx/nginx-common_1.24.0-2ubuntu7.3_all.deb  404  Not Found [IP: 91.189.91.82 80]", "E: Failed to fetch http://security.ubuntu.com/ubuntu/pool/main/n/nginx/nginx_1.24.0-2ubuntu7.3_amd64.deb  404  Not Found [IP: 91.189.91.82 80]", "E: Unable to fetch some archives, maybe run apt-get update or try with --fix-missing?"], "stdout": "Reading package lists...\nBuilding dependency tree...\nReading state information...\nThe following additional packages will be installed:\n  nginx-common\nSuggested packages:\n  fcgiwrap nginx-doc ssl-cert\nThe following NEW packages will be installed:\n  nginx nginx-common\n0 upgraded, 2 newly installed, 0 to remove and 0 not upgraded.\nNeed to get 551 kB of archives.\nAfter this operation, 1596 kB of additional disk space will be used.\nErr:1 http://security.ubuntu.com/ubuntu noble-security/main amd64 nginx-common all 1.24.0-2ubuntu7.3\n  404  Not Found [IP: 91.189.91.82 80]\nErr:2 http://security.ubuntu.com/ubuntu noble-security/main amd64 nginx amd64 1.24.0-2ubuntu7.3\n  404  Not Found [IP: 91.189.91.82 80]\n", "stdout_lines": ["Reading package lists...", "Building dependency tree...", "Reading state information...", "The following additional packages will be installed:", "  nginx-common", "Suggested packages:", "  fcgiwrap nginx-doc ssl-cert", "The following NEW packages will be installed:", "  nginx nginx-common", "0 upgraded, 2 newly installed, 0 to remove and 0 not upgraded.", "Need to get 551 kB of archives.", "After this operation, 1596 kB of additional disk space will be used.", "Err:1 http://security.ubuntu.com/ubuntu noble-security/main amd64 nginx-common all 1.24.0-2ubuntu7.3", "  404  Not Found [IP: 91.189.91.82 80]", "Err:2 http://security.ubuntu.com/ubuntu noble-security/main amd64 nginx amd64 1.24.0-2ubuntu7.3", "  404  Not Found [IP: 91.189.91.82 80]"]}
```

The nginx version being installed in the playbook is deprecated so I need to add a task updating the apt before installing.

```bash
- name: Update apt package cache
      ansible.builtin.apt:
        update_cache: true
        cache_valid_time: 3600
        
    - name: Install nginx
      ansible.builtin.apt:
        name: nginx
        state: latest
        update_cache: true
```

**10:**

Then I ran the playbook again. It got me a bit further, but I ran in to a new issue:

```bash
beasanssi@MacBook-Air-som-tillhor-Bea ansible % ansible-playbook -i inventory.ini site.yml

PLAY [Configure web servers] ******************************************************************************************************************************************************************************

TASK [Gathering Facts] ************************************************************************************************************************************************************************************
ok: [webserver1]
ok: [webserver2]

TASK [Update apt package cache] ***************************************************************************************************************************************************************************
ok: [webserver2]
ok: [webserver1]

TASK [Install nginx] **************************************************************************************************************************************************************************************
ok: [webserver2]
ok: [webserver1]

TASK [Ensure nginx is enabled and started] ****************************************************************************************************************************************************************
ok: [webserver2]
ok: [webserver1]

TASK [Deploy custom index.html] ***************************************************************************************************************************************************************************
changed: [webserver1]
changed: [webserver2]

TASK [Ensure nginx listens on port 80] ********************************************************************************************************************************************************************
ok: [webserver1]
ok: [webserver2]

TASK [Ensure IPv4 default server block exists] ************************************************************************************************************************************************************
changed: [webserver1]
changed: [webserver2]

RUNNING HANDLER [Restart nginx] ***************************************************************************************************************************************************************************
[ERROR]: Task failed: Module failed: Unable to restart service nginx: Job for nginx.service failed because the control process exited with error code.
See "systemctl status nginx.service" and "journalctl -xeu nginx.service" for details.

Origin: /Users/beasanssi/Desktop/thesis-project-eval-phase-2/ansible/site.yml:47:7

45
46   handlers:
47     - name: Restart nginx
         ^ column 7

fatal: [webserver1]: FAILED! => {"changed": false, "msg": "Unable to restart service nginx: Job for nginx.service failed because the control process exited with error code.\nSee \"systemctl status nginx.service\" and \"journalctl -xeu nginx.service\" for details.\n"}
fatal: [webserver2]: FAILED! => {"changed": false, "msg": "Unable to restart service nginx: Job for nginx.service failed because the control process exited with error code.\nSee \"systemctl status nginx.service\" and \"journalctl -xeu nginx.service\" for details.\n"}

PLAY RECAP ************************************************************************************************************************************************************************************************
webserver1                 : ok=7    changed=2    unreachable=0    failed=1    skipped=0    rescued=0    ignored=0   
webserver2                 : ok=7    changed=2    unreachable=0    failed=1    skipped=0    rescued=0    ignored=0   

beasanssi@MacBook-Air-som-tillhor-Bea ansible % 
```

I removed the tasks __Ensure IPv4 default server block exists__ and __Ensure nginx listens on port 80__ to see if it works. It didn't since something is wrongly configurated on nginx. So I rebuilt the servers again. The new output:

```bash
Apply complete! Resources: 16 added, 0 changed, 0 destroyed.

Outputs:

floating_ips = {
  "webserver1" = "194.47.170.137"
  "webserver2" = "194.47.170.83"
}
inventory_file = "./../ansible/inventory.ini"
server_ips = {
  "webserver1" = "192.168.10.216"
  "webserver2" = "192.168.10.36"
}
```

**11:**

Running the playbook keeps getting stuck on the task update and install nginx. After discussing with gpt I got the suggestion to try to update apt in the server directly to see if the process gets stuck there too. This worked on the server so I tried running the playbook again.

Since I only did this for one server, the playbook got stuck again. So did the same thing with the other server. And then tried running the playbook again.

```bash
beasanssi@MacBook-Air-som-tillhor-Bea ansible % ansible-playbook -i inventory.ini site.yml 

PLAY [Configure web servers] ******************************************************************************************************************************************************************************

TASK [Gathering Facts] ************************************************************************************************************************************************************************************
ok: [webserver2]
ok: [webserver1]

TASK [Update apt package cache] ***************************************************************************************************************************************************************************
ok: [webserver1]
ok: [webserver2]

TASK [Install nginx] **************************************************************************************************************************************************************************************
ok: [webserver1]
changed: [webserver2]

TASK [Ensure nginx is enabled and started] ****************************************************************************************************************************************************************
ok: [webserver1]
ok: [webserver2]

TASK [Deploy custom index.html] ***************************************************************************************************************************************************************************
changed: [webserver1]
changed: [webserver2]

PLAY RECAP ************************************************************************************************************************************************************************************************
webserver1                 : ok=5    changed=1    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0   
webserver2                 : ok=5    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0   

beasanssi@MacBook-Air-som-tillhor-Bea ansible % 
```

So i tried the floating ip in the browser after this, and they both worked!
