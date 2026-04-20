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

Next error:

```bash
 Error: Error creating openstack_compute_floatingip_associate_v2: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers/04b36e2e-4077-450f-8cb2-4d6c9f1dbd54/action], error message: {"badRequest": {"code": 400, "message": "Unable to associate floating IP 194.47.170.31 to fixed IP 192.168.199.47 for instance 04b36e2e-4077-450f-8cb2-4d6c9f1dbd54. Error: External network 76879e07-c093-4a08-9664-c7aed800b723 is not reachable from subnet 74fb8933-46f3-4627-9f42-198c08e540a9.  Therefore, cannot associate Port c2c9b4f9-9414-474b-948b-e3b42e27ccab with a Floating IP.\nNeutron server returns request_ids: ['req-c391292e-de09-4fb4-aa4c-1ff47ebfc658']"}}
│ 
│   with openstack_compute_floatingip_associate_v2.fip_assoc["webserver2"],
│   on main.tf line 233, in resource "openstack_compute_floatingip_associate_v2" "fip_assoc":
│  233: resource "openstack_compute_floatingip_associate_v2" "fip_assoc" {
│ 
╵
╷
│ Error: Error creating openstack_compute_floatingip_associate_v2: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers/c119a17e-33a0-4149-822d-5083108f2610/action], error message: {"badRequest": {"code": 400, "message": "Unable to associate floating IP 194.47.170.85 to fixed IP 192.168.199.98 for instance c119a17e-33a0-4149-822d-5083108f2610. Error: External network 76879e07-c093-4a08-9664-c7aed800b723 is not reachable from subnet 74fb8933-46f3-4627-9f42-198c08e540a9.  Therefore, cannot associate Port c3a99f49-17de-419b-bcfd-3e401c1f64c9 with a Floating IP.\nNeutron server returns request_ids: ['req-5b394351-bd02-4e3c-b06c-65a6317b188e']"}}
│ 
│   with openstack_compute_floatingip_associate_v2.fip_assoc["webserver1"],
│   on main.tf line 233, in resource "openstack_compute_floatingip_associate_v2" "fip_assoc":
│  233: resource "openstack_compute_floatingip_associate_v2" "fip_assoc" {
│ 
```

I was still missing a router to connect to the external network for the floating ips. The documentation said to use:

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

So I added this before trying again.

**4:**

```bash
╷
│ Error: No value for required variable
│ 
│   on variables.tf line 69:
│   69: variable "network_id" {
│ 
│ The root module input variable "network_id" is not set, and has no default value. Use a -var or -var-file command line argument to provide a value for this variable.
```

Apperently I forgot to remove the network id from variables.tf, so I removed the unused variable and tried destroying and building again. The output I got was:

```bash
Apply complete! Resources: 17 added, 0 changed, 0 destroyed.

Outputs:

inventory_file = "./../ansible/inventory.ini"
next_steps = <<EOT

✅ Infrastructure provisioned! Next steps:

1. Test SSH connectivity:
   cd ../ansible && ansible -i inventory.ini webservers -m ping

2. Run the Ansible playbook:
   ansible-playbook -i inventory.ini playbook.yml

3. Verify with curl:
       curl http://194.47.170.113
       curl http://194.47.171.196
   
EOT
security_group_id = "65656c50-80a4-47fc-a7f6-2f7a1a863247"
security_group_name = "bs222eh-2dv013-ht25-dev-web-sg"
webserver_ips = {
  "webserver1" = "194.47.170.113"
  "webserver2" = "194.47.171.196"
}
```

**5:**

I did this step of the instructions:

```bash
# Verify SSH connectivity
ansible webservers -m ping --private-key=~/.ssh/your_key
```

and got:

```bash
ERROR: Error reading config file (/Users/beasanssi/Desktop/thesis-project-eval-phase-2/ansible/ansible.cfg): While reading from '<string>' [line 21]: section 'defaults' already exists

Traceback (most recent call last):
  File "/opt/homebrew/Cellar/ansible/12.0.0/libexec/lib/python3.13/site-packages/ansible/config/manager.py", line 438, in _parse_config_file
    self._parsers[cfile].read_string(cfg_text)
    ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~^^^^^^^^^^
  File "/opt/homebrew/Cellar/python@3.13/3.13.7/Frameworks/Python.framework/Versions/3.13/lib/python3.13/configparser.py", line 763, in read_string
    self.read_file(sfile, source)
    ~~~~~~~~~~~~~~^^^^^^^^^^^^^^^
  File "/opt/homebrew/Cellar/python@3.13/3.13.7/Frameworks/Python.framework/Versions/3.13/lib/python3.13/configparser.py", line 758, in read_file
    self._read(f, source)
    ~~~~~~~~~~^^^^^^^^^^^
  File "/opt/homebrew/Cellar/python@3.13/3.13.7/Frameworks/Python.framework/Versions/3.13/lib/python3.13/configparser.py", line 1052, in _read
    ParsingError._raise_all(self._read_inner(fp, fpname))
                            ~~~~~~~~~~~~~~~~^^^^^^^^^^^^
  File "/opt/homebrew/Cellar/python@3.13/3.13.7/Frameworks/Python.framework/Versions/3.13/lib/python3.13/configparser.py", line 1081, in _read_inner
    self._handle_rest(st, line, fpname)
    ~~~~~~~~~~~~~~~~~^^^^^^^^^^^^^^^^^^
  File "/opt/homebrew/Cellar/python@3.13/3.13.7/Frameworks/Python.framework/Versions/3.13/lib/python3.13/configparser.py", line 1107, in _handle_rest
    self._handle_header(st, mo.group('header'), fpname) if mo else self._handle_option(st, line, fpname)
    ~~~~~~~~~~~~~~~~~~~^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
  File "/opt/homebrew/Cellar/python@3.13/3.13.7/Frameworks/Python.framework/Versions/3.13/lib/python3.13/configparser.py", line 1113, in _handle_header
    raise DuplicateSectionError(st.sectname, fpname,
                                st.lineno)
configparser.DuplicateSectionError: While reading from '<string>' [line 21]: section 'defaults' already exists

During handling of the above exception, another exception occurred:

Traceback (most recent call last):
  File "/opt/homebrew/Cellar/ansible/12.0.0/libexec/lib/python3.13/site-packages/ansible/cli/__init__.py", line 91, in <module>
    from ansible import constants as C
  File "/opt/homebrew/Cellar/ansible/12.0.0/libexec/lib/python3.13/site-packages/ansible/constants.py", line 18, in <module>
    config = ConfigManager()
  File "/opt/homebrew/Cellar/ansible/12.0.0/libexec/lib/python3.13/site-packages/ansible/config/manager.py", line 355, in __init__
    self._parse_config_file()
    ~~~~~~~~~~~~~~~~~~~~~~~^^
  File "/opt/homebrew/Cellar/ansible/12.0.0/libexec/lib/python3.13/site-packages/ansible/config/manager.py", line 440, in _parse_config_file
    raise AnsibleOptionsError("Error reading config file (%s): %s" % (cfile, to_native(e)))
ansible.errors.AnsibleOptionsError: Error reading config file (/Users/beasanssi/Desktop/thesis-project-eval-phase-2/ansible/ansible.cfg): While reading from '<string>' [line 21]: section 'defaults' already exists

```

Apperently the generated _ansible.cfg_ file declarated _default_ twice, so I removed the second one and tried with the ansible steps again.

**6:**

New error:

```bash
[ERROR]: Task failed: Failed to connect to the host via ssh: ssh: connect to host 194.47.170.113 port 22: Operation timed out

Task failed.
Origin: <adhoc 'ping' task>

{'action': 'ping', 'args': {}, 'timeout': 0, 'async_val': 0, 'poll': 15}

<<< caused by >>>

Failed to connect to the host via ssh: ssh: connect to host 194.47.170.113 port 22: Operation timed out

webserver1 | UNREACHABLE! => {
    "changed": false,
    "msg": "Task failed: Failed to connect to the host via ssh: ssh: connect to host 194.47.170.113 port 22: Operation timed out",
    "unreachable": true
}
[ERROR]: Task failed: Failed to connect to the host via ssh: ssh: connect to host 194.47.171.196 port 22: Operation timed out

Task failed.
Origin: <adhoc 'ping' task>

{'action': 'ping', 'args': {}, 'timeout': 0, 'async_val': 0, 'poll': 15}

<<< caused by >>>

Failed to connect to the host via ssh: ssh: connect to host 194.47.171.196 port 22: Operation timed out

webserver2 | UNREACHABLE! => {
    "changed": false,
    "msg": "Task failed: Failed to connect to the host via ssh: ssh: connect to host 194.47.171.196 port 22: Operation timed out",
    "unreachable": true
}
```

Gpt suggested I tried logging in to the server localy using my key and the floating ip's like this:

```bash
ssh -i ~/.ssh/<the name of the key> -o ConnectTimeout=10 ubuntu@194.47.170.113
```

When I did so I got:
```bash
ssh: connect to host 194.47.170.113 port 22: Operation timed out
```

The probable cause was the setting of _allowed_ssh_cidrs_, it was blocking my local ip from connecting to the servers. So I tried changing this to _"0.0.0.0/0"_ to see if that was the issue. Also gpt suggested I update my ansible.cfg to look like this so the correct sections were under default (since I removed the duplicated default)

```bash
# ============================================================
# ansible.cfg — Local Ansible configuration
#
# Ansible reads this file from the current directory and uses
# it to override global defaults. This ensures every team
# member gets consistent behaviour regardless of their
# personal Ansible configuration.
# ============================================================

[defaults]
# Path to the generated inventory (can be overridden with -i)
inventory = inventory.ini

# Reduce SSH connection overhead — Ansible reuses connections
# for 60 seconds instead of opening a new one for each task
# (a big performance win when running many tasks)
[ssh_connection]
pipelining = True
ssh_args = -o ControlMaster=auto -o ControlPersist=60s

# Disable host key checking at the Ansible level too
# (matches the inventory setting for consistency)
host_key_checking = False

# Show a human-readable callback format
stdout_callback = yaml

# Number of parallel hosts to configure at once
forks = 5

# Retry files clutter the directory; disable them
retry_files_enabled = False
```

**7:**

```bash
│ Error: Error in function call
│ 
│   on main.tf line 266, in resource "local_file" "ansible_inventory":
│  266:   content = templatefile("${path.module}/templates/inventory.tpl", {
│  267:     webservers = {
│  268:       for key, ws in var.webservers : key => {
│  269:         ansible_host = openstack_networking_floatingip_v2.fip[key].address
│  270:         hostname     = ws.name
│  271:       }
│  272:     }
│  273:     ssh_user = var.ssh_user
│  274:   })
│     ├────────────────
│     │ while calling templatefile(path, vars)
│     │ openstack_networking_floatingip_v2.fip is object with 2 attributes
│     │ path.module is "."
│     │ var.ssh_user is "ubuntu"
│     │ var.webservers is map of object with 2 elements
│ 
│ Call to function "templatefile" failed: function returned an inconsistent result.
╵
```

I removed the _# Generated at: ${timestamp()}_ from the inventory template in terraform since plan and apply timestamps can differ and results in inconsistency. I ran apply again:

```bash
Apply complete! Resources: 1 added, 0 changed, 0 destroyed.

Outputs:

inventory_file = "./../ansible/inventory.ini"
next_steps = <<EOT

✅ Infrastructure provisioned! Next steps:

1. Test SSH connectivity:
   cd ../ansible && ansible -i inventory.ini webservers -m ping

2. Run the Ansible playbook:
   ansible-playbook -i inventory.ini playbook.yml

3. Verify with curl:
       curl http://194.47.170.113
       curl http://194.47.171.196
   
EOT
security_group_id = "65656c50-80a4-47fc-a7f6-2f7a1a863247"
security_group_name = "bs222eh-2dv013-ht25-dev-web-sg"
webserver_ips = {
  "webserver1" = "194.47.170.113"
  "webserver2" = "194.47.171.196"
}
```

After the apply worked, I ran this according to the instructions:

```bash
# Verify SSH connectivity
ansible webservers -m ping --private-key=~/.ssh/your_key
```

and got this output:

```bash
beasanssi@MacBook-Air-som-tillhor-Bea ansible % ansible webservers -m ping --private-key=~/.ssh/your_key
[WARNING]: Host 'webserver2' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
webserver2 | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3.12"
    },
    "changed": false,
    "ping": "pong"
}
[WARNING]: Host 'webserver1' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
webserver1 | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3.12"
    },
    "changed": false,
    "ping": "pong"
}
```

Next step was running the playbook. I got this output:

```bash
[WARNING]: Deprecation warnings can be disabled by setting `deprecation_warnings=False` in ansible.cfg.
[DEPRECATION WARNING]: community.general.yaml has been deprecated. The plugin has been superseded by the the option `result_format=yaml` in callback plugin ansible.builtin.default from ansible-core 2.13 onwards. This feature will be removed from collection 'community.general' version 12.0.0.

PLAY [Configure web servers with nginx] **************************************************************************************************************************************************************************************************************************

TASK [Gathering Facts] *******************************************************************************************************************************************************************************************************************************************
[WARNING]: Host 'webserver1' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
ok: [webserver1]
[WARNING]: Host 'webserver2' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
ok: [webserver2]

TASK [Wait for SSH to become available] **************************************************************************************************************************************************************************************************************************
ok: [webserver1]
ok: [webserver2]

TASK [Update apt cache (Debian/Ubuntu)] **************************************************************************************************************************************************************************************************************************
changed: [webserver1]
changed: [webserver2]

TASK [Install nginx (Debian/Ubuntu)] *****************************************************************************************************************************************************************************************************************************
changed: [webserver2]
changed: [webserver1]

TASK [Install EPEL repository (RedHat/CentOS)] *******************************************************************************************************************************************************************************************************************
skipping: [webserver1]
skipping: [webserver2]

TASK [Install nginx (RedHat/CentOS)] *****************************************************************************************************************************************************************************************************************************
skipping: [webserver1]
skipping: [webserver2]

TASK [Ensure default nginx site is enabled (Debian/Ubuntu)] ******************************************************************************************************************************************************************************************************
ok: [webserver2]
ok: [webserver1]

TASK [Deploy custom index.html] **********************************************************************************************************************************************************************************************************************************
changed: [webserver2]
changed: [webserver1]

TASK [Ensure nginx is started and enabled at boot] ***************************************************************************************************************************************************************************************************************
ok: [webserver2]
ok: [webserver1]

TASK [Verify nginx is responding on port 80] *********************************************************************************************************************************************************************************************************************
ok: [webserver1]
ok: [webserver2]

TASK [Confirm correct content is served] *************************************************************************************************************************************************************************************************************************
ok: [webserver2] => changed=false 
  msg: ✅ webserver2 is serving the correct content
ok: [webserver1] => changed=false 
  msg: ✅ webserver1 is serving the correct content

RUNNING HANDLER [Reload nginx] ***********************************************************************************************************************************************************************************************************************************
changed: [webserver1]
changed: [webserver2]

PLAY RECAP *******************************************************************************************************************************************************************************************************************************************************
webserver1                 : ok=10   changed=4    unreachable=0    failed=0    skipped=2    rescued=0    ignored=0   
webserver2                 : ok=10   changed=4    unreachable=0    failed=0    skipped=2    rescued=0    ignored=0   

```

Next step was trying the ips on the browser. They both worked!
