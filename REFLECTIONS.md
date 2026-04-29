# Reflections

Started by setting up files in the generated structure. Also add GitLab CI/CD protected/masked variables before executing anything. After doing so I started running the commands in the instructions. The instructions are not easy to read, and they don't really provide manual setup. Instead all of this is supposed to be done in the pipeline. So I try to look att the pipeline and run the commands from there to see if the infrastructure is correctly built. The instructions said:

```bash
If you also want Ansible execution in the same pipeline, you can add another stage after `apply` to:

- install Ansible
- consume the generated inventory
- run `ansible-playbook site.yml`

Your task only explicitly required Terraform execution in CI, so the provided pipeline focuses on Terraform.
```

So this is not setup to also run ansible.

## Issues

**1:**

```bash
beasanssi@MacBook-Air-som-tillhor-Bea terraform % terraform init
Initializing the backend...
╷
│ Error: address argument is required
│ 
│ 
╵
beasanssi@MacBook-Air-som-tillhor-Bea terraform % 
```
I needed to export all the variables from the instructions. To keep them safe I added them in an .env file and added that file to gitignore. I sourced the env file in the terminal and ran _terraform init_ again.

```bash
beasanssi@MacBook-Air-som-tillhor-Bea terraform % terraform init -reconfigure
Initializing the backend...

Successfully configured the backend "http"! Terraform will automatically
use this backend unless the backend configuration changes.
Initializing provider plugins...
- Finding terraform-provider-openstack/openstack versions matching "~> 1.54"...
- Finding hashicorp/local versions matching "~> 2.5"...
- Installing terraform-provider-openstack/openstack v1.54.1...
- Installed terraform-provider-openstack/openstack v1.54.1 (self-signed, key ID 4F80527A391BEFD2)
- Installing hashicorp/local v2.8.0...
- Installed hashicorp/local v2.8.0 (signed by HashiCorp)
Partner and community providers are signed by their developers.
If you'd like to know more about provider signing, you can read about it here:
https://developer.hashicorp.com/terraform/cli/plugins/signing
Terraform has created a lock file .terraform.lock.hcl to record the provider
selections it made above. Include this file in your version control repository
so that Terraform can guarantee to make the same selections by default when
you run "terraform init" in the future.

Terraform has been successfully initialized!

You may now begin working with Terraform. Try running "terraform plan" to see
any changes that are required for your infrastructure. All Terraform commands
should now work.

If you ever set or change modules or backend configuration for Terraform,
rerun this command to reinitialize your working directory. If you forget, other
commands will detect it and remind you to do so if necessary.
```

I then ran _terraform validate_

**2:**

```bash
beasanssi@MacBook-Air-som-tillhor-Bea terraform % terraform validate
╷
│ Error: Reference to undeclared input variable
│ 
│   on main.tf line 2, in provider "openstack":
│    2:   auth_url    = var.auth_url
│ 
│ An input variable with the name "auth_url" has not been declared. This variable can be declared with a variable "auth_url" {} block.
╵
╷
│ Error: Reference to undeclared input variable
│ 
│   on main.tf line 3, in provider "openstack":
│    3:   region      = var.region
│ 
│ An input variable with the name "region" has not been declared. This variable can be declared with a variable "region" {} block.
╵
╷
│ Error: Reference to undeclared input variable
│ 
│   on main.tf line 4, in provider "openstack":
│    4:   tenant_name = var.tenant_name
│ 
│ An input variable with the name "tenant_name" has not been declared. This variable can be declared with a variable "tenant_name" {} block.
╵
╷
│ Error: Reference to undeclared input variable
│ 
│   on main.tf line 5, in provider "openstack":
│    5:   user_name   = var.user_name
│ 
│ An input variable with the name "user_name" has not been declared. This variable can be declared with a variable "user_name" {} block.
╵
╷
│ Error: Reference to undeclared input variable
│ 
│   on main.tf line 6, in provider "openstack":
│    6:   password    = var.password
│ 
│ An input variable with the name "password" has not been declared. This variable can be declared with a variable "password" {} block.
```

I removed the variables from provider "openstack" in main.tf since I sourced the rc file from OpenStack. I then ran the validate again

```bash
Success! The configuration is valid.
```

Next step was to run _terraform apply -auto-approve_

**3:**

```bash
╷
│ Warning: Value for undeclared variable
│ 
│ The root module does not declare a variable named "user_name" but a value was found in file "terraform.tfvars". If you meant to use this value, add a "variable" block to the configuration.
│ 
│ To silence these warnings, use TF_VAR_... environment variables to provide certain "global" settings to all configurations in your organization. To reduce the verbosity of these warnings, use the -compact-warnings option.
╵
╷
│ Warning: Value for undeclared variable
│ 
│ The root module does not declare a variable named "region" but a value was found in file "terraform.tfvars". If you meant to use this value, add a "variable" block to the configuration.
│ 
│ To silence these warnings, use TF_VAR_... environment variables to provide certain "global" settings to all configurations in your organization. To reduce the verbosity of these warnings, use the -compact-warnings option.
╵
╷
│ Warning: Values for undeclared variables
│ 
│ In addition to the other similar warnings shown, 1 other variable(s) defined without being declared.
╵
╷
│ Warning: Argument is deprecated
│ 
│   with provider["registry.terraform.io/terraform-provider-openstack/openstack"],
│   on main.tf line 1, in provider "openstack":
│    1: provider "openstack" {}
│ 
│ Users not using loadbalancer resources can ignore this message. Support for neutron-lbaas will be removed on next major release. Octavia will be the only supported method for loadbalancer resources. Users using octavia will have to remove
│ 'use_octavia' option from the provider configuration block. Users using neutron-lbaas will have to migrate/upgrade to octavia.
╵
╷
│ Error: Your query returned no results. Please change your search criteria and try again.
│ 
│   with data.openstack_networking_network_v2.internal,
│   on main.tf line 3, in data "openstack_networking_network_v2" "internal":
│    3: data "openstack_networking_network_v2" "internal" {
│ 
╵
╷
│ Error: Your query returned no results. Please change your search criteria and try again.
│ 
│   with data.openstack_networking_network_v2.external,
│   on main.tf line 7, in data "openstack_networking_network_v2" "external":
│    7: data "openstack_networking_network_v2" "external" {
│ 
╵
```

I removed the variables from tfvars since they are already sourced. The remaining issue is that the main file was not creating an internal network, it was assuming this already exists. Which it dosn't. I checked the documentation on _registry.terraform.io_ to add this resource. The documentation looked like this:

```bash
esource "openstack_networking_network_v2" "network_1" {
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

So I added it to the main.tf file. I ran init and validate again and got: 

```bash
beasanssi@MacBook-Air-som-tillhor-Bea terraform % terraform validate         
╷
│ Error: Reference to undeclared resource
│ 
│   on main.tf line 196, in resource "openstack_networking_port_v2" "web_ports":
│  196:   network_id = data.openstack_networking_network_v2.network_1.id
│ 
│ A data resource "openstack_networking_network_v2" "network_1" has not been declared in the root module.
╵
╷
│ Error: Reference to undeclared resource
│ 
│   on main.tf line 205, in resource "openstack_networking_port_v2" "lb_port":
│  205:   network_id = data.openstack_networking_network_v2.network_1.id
│ 
│ A data resource "openstack_networking_network_v2" "network_1" has not been declared in the root module.
╵
╷
│ Error: Reference to undeclared resource
│ 
│   on main.tf line 214, in resource "openstack_networking_port_v2" "nfs_port":
│  214:   network_id = data.openstack_networking_network_v2.network_1.id
│ 
│ A data resource "openstack_networking_network_v2" "network_1" has not been declared in the root module.
╵
```

The resources was still using data. So I updated them to not use data. I ran init and validate again and it worked. Next step was to run _terraform apply -auto-approve_.

**4:**

```bash
│ Error: Your query returned no results. Please change your search criteria and try again.
│ 
│   with data.openstack_networking_network_v2.external,
│   on main.tf line 3, in data "openstack_networking_network_v2" "external":
│    3: data "openstack_networking_network_v2" "external" {
│ 
╵
Releasing state lock. This may take a few moments...
```

I was still getting this error. I was using the wrong one. Apperantly the school had removed the public network, so "campus" was the only one to choose now. I updated my variables and ran the commands again.

**5:**

```bash
│ Error: Error creating openstack_networking_port_v2: Bad request with: [POST https://cumulus.lnu.se:9696/v2.0/ports], error message: {"NeutronError": {"type": "InvalidIpForSubnet", "message": "IP address 192.168.199.10 is not a valid IP for the specified subnet.", "detail": ""}}
│ 
│   with openstack_networking_port_v2.port_1,
│   on main.tf line 19, in resource "openstack_networking_port_v2" "port_1":
│   19: resource "openstack_networking_port_v2" "port_1" {
│ 
╵
╷
│ Error: Error associating openstack_networking_floatingip_associate_v2 floating_ip 80b989df-64da-443f-9fc3-a2e62e0bde1d with port 37d4c58c-bc77-4879-848e-09862f12d2b7: Bad request with: [PUT https://cumulus.lnu.se:9696/v2.0/floatingips/80b989df-64da-443f-9fc3-a2e62e0bde1d], error message: {"NeutronError": {"type": "BadRequest", "message": "Bad floatingip request: Cannot add floating IP to port 37d4c58c-bc77-4879-848e-09862f12d2b7 that has no fixed IPv4 addresses.", "detail": ""}}
│ 
│   with openstack_networking_floatingip_associate_v2.lb_assoc,
│   on main.tf line 229, in resource "openstack_networking_floatingip_associate_v2" "lb_assoc":
│  229: resource "openstack_networking_floatingip_associate_v2" "lb_assoc" {
│ 
╵
╷
│ Error: Error associating openstack_networking_floatingip_associate_v2 floating_ip 60dc9ccf-2fdc-4936-bebf-61a1f696b54e with port 18d85413-6acb-45c7-a1ae-a852bdf67cef: Bad request with: [PUT https://cumulus.lnu.se:9696/v2.0/floatingips/60dc9ccf-2fdc-4936-bebf-61a1f696b54e], error message: {"NeutronError": {"type": "BadRequest", "message": "Bad floatingip request: Cannot add floating IP to port 18d85413-6acb-45c7-a1ae-a852bdf67cef that has no fixed IPv4 addresses.", "detail": ""}}
│ 
│   with openstack_networking_floatingip_associate_v2.nfs_assoc,
│   on main.tf line 239, in resource "openstack_networking_floatingip_associate_v2" "nfs_assoc":
│  239: resource "openstack_networking_floatingip_associate_v2" "nfs_assoc" {
│ 
╵
╷
│ Error: Error associating openstack_networking_floatingip_associate_v2 floating_ip f9ec43c3-58f7-450e-9d36-bc9390a0bece with port 579fbf5b-012d-4489-95e7-8be7a25d50af: Bad request with: [PUT https://cumulus.lnu.se:9696/v2.0/floatingips/f9ec43c3-58f7-450e-9d36-bc9390a0bece], error message: {"NeutronError": {"type": "BadRequest", "message": "Bad floatingip request: Cannot add floating IP to port 579fbf5b-012d-4489-95e7-8be7a25d50af that has no fixed IPv4 addresses.", "detail": ""}}
│ 
│   with openstack_networking_floatingip_associate_v2.web_assoc[0],
│   on main.tf line 250, in resource "openstack_networking_floatingip_associate_v2" "web_assoc":
│  250: resource "openstack_networking_floatingip_associate_v2" "web_assoc" {
│ 
╵
╷
│ Error: Error associating openstack_networking_floatingip_associate_v2 floating_ip caf754e1-9fa8-460d-a557-455a5cf95105 with port bfb939ed-328d-4722-8729-023498fae3c9: Bad request with: [PUT https://cumulus.lnu.se:9696/v2.0/floatingips/caf754e1-9fa8-460d-a557-455a5cf95105], error message: {"NeutronError": {"type": "BadRequest", "message": "Bad floatingip request: Cannot add floating IP to port bfb939ed-328d-4722-8729-023498fae3c9 that has no fixed IPv4 addresses.", "detail": ""}}
│ 
│   with openstack_networking_floatingip_associate_v2.web_assoc[1],
│   on main.tf line 250, in resource "openstack_networking_floatingip_associate_v2" "web_assoc":
│  250: resource "openstack_networking_floatingip_associate_v2" "web_assoc" {
│ 
╵
╷
│ Error: Error creating OpenStack server: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers], error message: {"badRequest": {"code": 400, "message": "Port 579fbf5b-012d-4489-95e7-8be7a25d50af requires a FixedIP in order to be used."}}
│ 
│   with openstack_compute_instance_v2.web[0],
│   on main.tf line 260, in resource "openstack_compute_instance_v2" "web":
│  260: resource "openstack_compute_instance_v2" "web" {
│ 
╵
╷
│ Error: Error creating OpenStack server: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers], error message: {"badRequest": {"code": 400, "message": "Port bfb939ed-328d-4722-8729-023498fae3c9 requires a FixedIP in order to be used."}}
│ 
│   with openstack_compute_instance_v2.web[1],
│   on main.tf line 260, in resource "openstack_compute_instance_v2" "web":
│  260: resource "openstack_compute_instance_v2" "web" {
│ 
╵
╷
│ Error: Error creating OpenStack server: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers], error message: {"badRequest": {"code": 400, "message": "Port 37d4c58c-bc77-4879-848e-09862f12d2b7 requires a FixedIP in order to be used."}}
│ 
│   with openstack_compute_instance_v2.lb,
│   on main.tf line 274, in resource "openstack_compute_instance_v2" "lb":
│  274: resource "openstack_compute_instance_v2" "lb" {
│ 
╵
╷
│ Error: Error creating OpenStack server: Bad request with: [POST https://cumulus.lnu.se:8774/v2.1/servers], error message: {"badRequest": {"code": 400, "message": "Port 18d85413-6acb-45c7-a1ae-a852bdf67cef requires a FixedIP in order to be used."}}
│ 
│   with openstack_compute_instance_v2.nfs,
│   on main.tf line 287, in resource "openstack_compute_instance_v2" "nfs":
│  287: resource "openstack_compute_instance_v2" "nfs" {
│ 
╵
╷
│ Error: Error creating openstack_blockstorage_volume_v3: Expected HTTP response code [202] when accessing [POST https://cumulus.lnu.se:8776/v3/ff0c1b26e57049959efbb07c87b7711d/volumes], but got 413 instead
│ {"overLimit": {"code": 413, "message": "VolumeLimitExceeded: Maximum number of volumes allowed (0) exceeded for quota 'volumes'.", "retryAfter": "0"}}
│ 
│   with openstack_blockstorage_volume_v3.nfs_data,
│   on main.tf line 304, in resource "openstack_blockstorage_volume_v3" "nfs_data":
│  304: resource "openstack_blockstorage_volume_v3" "nfs_data" {
│ 
╵
╷
│ Error: Invalid index
│ 
│   on main.tf line 322, in resource "local_file" "ansible_inventory":
│  322:     web_private_ips    = openstack_networking_port_v2.web_ports[*].all_fixed_ips[0]
│ 
│ The given key does not identify an element in this collection value: the collection has no elements.
╵
╷
│ Error: Invalid index
│ 
│   on main.tf line 322, in resource "local_file" "ansible_inventory":
│  322:     web_private_ips    = openstack_networking_port_v2.web_ports[*].all_fixed_ips[0]
│ 
│ The given key does not identify an element in this collection value: the collection has no elements.
╵
╷
│ Error: Invalid index
│ 
│   on main.tf line 324, in resource "local_file" "ansible_inventory":
│  324:     lb_private_ip      = openstack_networking_port_v2.lb_port.all_fixed_ips[0]
│     ├────────────────
│     │ openstack_networking_port_v2.lb_port.all_fixed_ips is empty list of string
│ 
│ The given key does not identify an element in this collection value: the collection has no elements.
╵
╷
│ Error: Invalid index
│ 
│   on main.tf line 326, in resource "local_file" "ansible_inventory":
│  326:     nfs_private_ip     = openstack_networking_port_v2.nfs_port.all_fixed_ips[0]
│     ├────────────────
│     │ openstack_networking_port_v2.nfs_port.all_fixed_ips is empty list of string
│ 
│ The given key does not identify an element in this collection value: the collection has no elements.
╵
╷
│ Error: Invalid index
│ 
│   on outputs.tf line 14, in output "web_private_ips":
│   14:   value = openstack_networking_port_v2.web_ports[*].all_fixed_ips[0]
│ 
│ The given key does not identify an element in this collection value: the collection has no elements.
╵
╷
│ Error: Invalid index
│ 
│   on outputs.tf line 14, in output "web_private_ips":
│   14:   value = openstack_networking_port_v2.web_ports[*].all_fixed_ips[0]
│ 
│ The given key does not identify an element in this collection value: the collection has no elements.
╵
╷
│ Error: Invalid index
│ 
│   on outputs.tf line 18, in output "lb_private_ip":
│   18:   value = openstack_networking_port_v2.lb_port.all_fixed_ips[0]
│     ├────────────────
│     │ openstack_networking_port_v2.lb_port.all_fixed_ips is empty list of string
│ 
│ The given key does not identify an element in this collection value: the collection has no elements.
╵
╷
│ Error: Invalid index
│ 
│   on outputs.tf line 22, in output "nfs_private_ip":
│   22:   value = openstack_networking_port_v2.nfs_port.all_fixed_ips[0]
│     ├────────────────
│     │ openstack_networking_port_v2.nfs_port.all_fixed_ips is empty list of string
│ 
│ The given key does not identify an element in this collection value: the collection has no elements.
```

The hardcoded ip address was giving issues since it wasn't the same as the internal subnet cidr. So I removed it. Also the web ports were only reffering to the network and not the subnet. So I needed to change this by adding fixed ip with a refferal to the subnet. The same thing for the lb port and the nfs port. GPT suggested that i removed the port and instance that I added since it seems that they are not needed. After making these changes I ran the commands again


**6:**

```bash
│ Error: Invalid index
│ 
│   on main.tf line 313, in resource "local_file" "ansible_inventory":
│  313:     web_private_ips    = openstack_networking_port_v2.web_ports[*].all_fixed_ips[0]
│ 
│ The given key does not identify an element in this collection value: the collection has no elements.
╵
╷
│ Error: Invalid index
│ 
│   on main.tf line 313, in resource "local_file" "ansible_inventory":
│  313:     web_private_ips    = openstack_networking_port_v2.web_ports[*].all_fixed_ips[0]
│ 
│ The given key does not identify an element in this collection value: the collection has no elements.
╵
╷
│ Error: Invalid index
│ 
│   on main.tf line 315, in resource "local_file" "ansible_inventory":
│  315:     lb_private_ip      = openstack_networking_port_v2.lb_port.all_fixed_ips[0]
│     ├────────────────
│     │ openstack_networking_port_v2.lb_port.all_fixed_ips is empty list of string
│ 
│ The given key does not identify an element in this collection value: the collection has no elements.
╵
╷
│ Error: Invalid index
│ 
│   on main.tf line 317, in resource "local_file" "ansible_inventory":
│  317:     nfs_private_ip     = openstack_networking_port_v2.nfs_port.all_fixed_ips[0]
│     ├────────────────
│     │ openstack_networking_port_v2.nfs_port.all_fixed_ips is empty list of string
│ 
│ The given key does not identify an element in this collection value: the collection has no elements.
╵
╷
│ Error: Invalid index
│ 
│   on outputs.tf line 14, in output "web_private_ips":
│   14:   value = openstack_networking_port_v2.web_ports[*].all_fixed_ips[0]
│ 
│ The given key does not identify an element in this collection value: the collection has no elements.
╵
╷
│ Error: Invalid index
│ 
│   on outputs.tf line 14, in output "web_private_ips":
│   14:   value = openstack_networking_port_v2.web_ports[*].all_fixed_ips[0]
│ 
│ The given key does not identify an element in this collection value: the collection has no elements.
╵
╷
│ Error: Invalid index
│ 
│   on outputs.tf line 18, in output "lb_private_ip":
│   18:   value = openstack_networking_port_v2.lb_port.all_fixed_ips[0]
│     ├────────────────
│     │ openstack_networking_port_v2.lb_port.all_fixed_ips is empty list of string
│ 
│ The given key does not identify an element in this collection value: the collection has no elements.
╵
╷
│ Error: Invalid index
│ 
│   on outputs.tf line 22, in output "nfs_private_ip":
│   22:   value = openstack_networking_port_v2.nfs_port.all_fixed_ips[0]
│     ├────────────────
│     │ openstack_networking_port_v2.nfs_port.all_fixed_ips is empty list of string
│ 
│ The given key does not identify an element in this collection value: the collection has no elements.
```

Even though I added the subnet as the fixed IP in the ports I kept on getting the same error. After checking with GPT I got the suggestion to add a router for the floating IPs like this:

```bash
resource "openstack_networking_router_v2" "router_1" {
  name                = "${var.instance_name_prefix}-router"
  external_network_id = data.openstack_networking_network_v2.external.id
}

resource "openstack_networking_router_interface_v2" "router_interface_1" {
  router_id = openstack_networking_router_v2.router_1.id
  subnet_id = openstack_networking_subnet_v2.subnet_1.id
}
```

Also I needed to run terraform destroy since the fixed IPs were not working yet. When I did so I got this error:

**7:**

```bash
╷
│ Error: Invalid index
│ 
│   on main.tf line 324, in resource "local_file" "ansible_inventory":
│  324:       for port in openstack_networking_port_v2.web_ports : port.all_fixed_ips[0]
│     ├────────────────
│     │ port.all_fixed_ips is empty list of string
│ 
│ The given key does not identify an element in this collection value: the collection has no elements.
╵
╷
│ Error: Invalid index
│ 
│   on main.tf line 324, in resource "local_file" "ansible_inventory":
│  324:       for port in openstack_networking_port_v2.web_ports : port.all_fixed_ips[0]
│     ├────────────────
│     │ port.all_fixed_ips is empty list of string
│ 
│ The given key does not identify an element in this collection value: the collection has no elements.
╵
╷
│ Error: Invalid index
│ 
│   on main.tf line 327, in resource "local_file" "ansible_inventory":
│  327:     lb_private_ip      = openstack_networking_port_v2.lb_port.all_fixed_ips[0]
│     ├────────────────
│     │ openstack_networking_port_v2.lb_port.all_fixed_ips is empty list of string
│ 
│ The given key does not identify an element in this collection value: the collection has no elements.
╵
╷
│ Error: Invalid index
│ 
│   on main.tf line 329, in resource "local_file" "ansible_inventory":
│  329:     nfs_private_ip     = openstack_networking_port_v2.nfs_port.all_fixed_ips[0]
│     ├────────────────
│     │ openstack_networking_port_v2.nfs_port.all_fixed_ips is empty list of string
│ 
│ The given key does not identify an element in this collection value: the collection has no elements.
╵
╷
│ Error: Invalid index
│ 
│   on outputs.tf line 15, in output "web_private_ips":
│   15:     for port in openstack_networking_port_v2.web_ports : port.all_fixed_ips[0]
│     ├────────────────
│     │ port.all_fixed_ips is empty list of string
│ 
│ The given key does not identify an element in this collection value: the collection has no elements.
╵
╷
│ Error: Invalid index
│ 
│   on outputs.tf line 15, in output "web_private_ips":
│   15:     for port in openstack_networking_port_v2.web_ports : port.all_fixed_ips[0]
│     ├────────────────
│     │ port.all_fixed_ips is empty list of string
│ 
│ The given key does not identify an element in this collection value: the collection has no elements.
╵
╷
│ Error: Invalid index
│ 
│   on outputs.tf line 20, in output "lb_private_ip":
│   20:   value = openstack_networking_port_v2.lb_port.all_fixed_ips[0]
│     ├────────────────
│     │ openstack_networking_port_v2.lb_port.all_fixed_ips is empty list of string
│ 
│ The given key does not identify an element in this collection value: the collection has no elements.
╵
╷
│ Error: Invalid index
│ 
│   on outputs.tf line 24, in output "nfs_private_ip":
│   24:   value = openstack_networking_port_v2.nfs_port.all_fixed_ips[0]
│     ├────────────────
│     │ openstack_networking_port_v2.nfs_port.all_fixed_ips is empty list of string
│ 
│ The given key does not identify an element in this collection value: the collection has no elements.
```

I needed to comment out the whole local file part in main and outputs.tf and then run _terraform destroy_ again.

```bash
Destroy complete! Resources: 28 destroyed.
```

After destroy worked I added back what i commented out and ran init, validate, plan and apply again.

```bash
Apply complete! Resources: 39 added, 0 changed, 0 destroyed.

Outputs:

lb_private_ip = "10.10.0.122"
lb_public_ip = "172.27.61.214"
nfs_private_ip = "10.10.0.215"
nfs_public_ip = "172.27.60.221"
web_private_ips = [
  "10.10.0.152",
  "10.10.0.31",
]
web_public_ips = [
  "172.27.63.48",
  "172.27.61.202",
]
```

After asking GPT how to manually test the ansible configuration I got the suggestion to run this:

```bash
ansible all -i inventory.ini -m ping
```

**8:**

```bash
[ERROR]: Task failed: Failed to connect to the host via ssh: ssh: connect to host 172.27.63.48 port 22: Operation timed out
Origin: <adhoc 'ping' task>

{'action': 'ping', 'args': {}, 'timeout': 0, 'async_val': 0, 'poll': 15}

web1 | UNREACHABLE! => {
    "changed": false,
    "msg": "Task failed: Failed to connect to the host via ssh: ssh: connect to host 172.27.63.48 port 22: Operation timed out",
    "unreachable": true
}
[ERROR]: Task failed: Failed to connect to the host via ssh: ssh: connect to host 172.27.61.202 port 22: Operation timed out
Origin: <adhoc 'ping' task>

{'action': 'ping', 'args': {}, 'timeout': 0, 'async_val': 0, 'poll': 15}

web2 | UNREACHABLE! => {
    "changed": false,
    "msg": "Task failed: Failed to connect to the host via ssh: ssh: connect to host 172.27.61.202 port 22: Operation timed out",
    "unreachable": true
}
[ERROR]: Task failed: Failed to connect to the host via ssh: ssh: connect to host 172.27.61.214 port 22: Operation timed out
Origin: <adhoc 'ping' task>

{'action': 'ping', 'args': {}, 'timeout': 0, 'async_val': 0, 'poll': 15}

lb1 | UNREACHABLE! => {
    "changed": false,
    "msg": "Task failed: Failed to connect to the host via ssh: ssh: connect to host 172.27.61.214 port 22: Operation timed out",
    "unreachable": true
}
[ERROR]: Task failed: Failed to connect to the host via ssh: ssh: connect to host 172.27.60.221 port 22: Operation timed out
Origin: <adhoc 'ping' task>

{'action': 'ping', 'args': {}, 'timeout': 0, 'async_val': 0, 'poll': 15}

nfs1 | UNREACHABLE! => {
    "changed": false,
    "msg": "Task failed: Failed to connect to the host via ssh: ssh: connect to host 172.27.60.221 port 22: Operation timed out",
    "unreachable": true
}
```

GPT also said I could run this command:

```bash
ANSIBLE_HOST_KEY_CHECKING=False ansible-playbook -i inventory.ini site.yml
```

This gave this output:

```bash

PLAY [Configure NFS server] ************************************************************************************************************************************************************************************************************************

TASK [Gathering Facts] *****************************************************************************************************************************************************************************************************************************
[ERROR]: Task failed: Failed to connect to the host via ssh: ssh: connect to host 172.27.60.221 port 22: Operation timed out
fatal: [nfs1]: UNREACHABLE! => {"changed": false, "msg": "Task failed: Failed to connect to the host via ssh: ssh: connect to host 172.27.60.221 port 22: Operation timed out", "unreachable": true}

PLAY RECAP *****************************************************************************************************************************************************************************************************************************************
nfs1                       : ok=0    changed=0    unreachable=1    failed=0    skipped=0    rescued=0    ignored=0   

```

It seems as the _ssh_allowed_cidr_ was to strict, so I tried changing it to _"0.0.0.0/0"_ to see if it works. I tried running the ping command again

**9:**

```bash
[ERROR]: Task failed: Failed to connect to the host via ssh: Host key verification failed.
Origin: <adhoc 'ping' task>

{'action': 'ping', 'args': {}, 'timeout': 0, 'async_val': 0, 'poll': 15}

web2 | UNREACHABLE! => {
    "changed": false,
    "msg": "Task failed: Failed to connect to the host via ssh: Host key verification failed.",
    "unreachable": true
}
nfs1 | UNREACHABLE! => {
    "changed": false,
    "msg": "Task failed: Failed to connect to the host via ssh: Host key verification failed.",
    "unreachable": true
}
lb1 | UNREACHABLE! => {
    "changed": false,
    "msg": "Task failed: Failed to connect to the host via ssh: Host key verification failed.",
    "unreachable": true
}
[WARNING]: Host 'web1' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
web1 | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3.12"
    },
    "changed": false,
    "ping": "pong"
}
```

I also tried running the ansible playbook again

```bash

PLAY [Configure NFS server] ************************************************************************************************************************************************************************************************************************

TASK [Gathering Facts] *****************************************************************************************************************************************************************************************************************************
[WARNING]: Host 'nfs1' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
ok: [nfs1]

TASK [Install NFS packages] ************************************************************************************************************************************************************************************************************************
changed: [nfs1]

TASK [Create filesystem on attached volume] ********************************************************************************************************************************************************************************************************
[ERROR]: Task failed: Module failed: Device /dev/vdb not found.
Origin: /Users/beasanssi/Desktop/thesis-project-eval-phase-2/ansible/nfs.yml:13:7

11         update_cache: true
12
13     - name: Create filesystem on attached volume
         ^ column 7

fatal: [nfs1]: FAILED! => {"changed": false, "msg": "Device /dev/vdb not found."}

PLAY RECAP *****************************************************************************************************************************************************************************************************************************************
nfs1                       : ok=2    changed=1    unreachable=0    failed=1    skipped=0    rescued=0    ignored=0 
```

I hadn't added the fingerprint to both of the floating ips, so I did and tried again

```bash
[ERROR]: Task failed: Failed to connect to the host via ssh: Host key verification failed.
Origin: <adhoc 'ping' task>

{'action': 'ping', 'args': {}, 'timeout': 0, 'async_val': 0, 'poll': 15}

lb1 | UNREACHABLE! => {
    "changed": false,
    "msg": "Task failed: Failed to connect to the host via ssh: Host key verification failed.",
    "unreachable": true
}
[WARNING]: Host 'web2' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
web2 | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3.12"
    },
    "changed": false,
    "ping": "pong"
}
[WARNING]: Host 'web1' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
web1 | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3.12"
    },
    "changed": false,
    "ping": "pong"
}
[WARNING]: Host 'nfs1' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
nfs1 | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3.12"
    },
    "changed": false,
    "ping": "pong"
}
```

```bash

PLAY [Configure NFS server] ************************************************************************************************************************************************************************************************************************

TASK [Gathering Facts] *****************************************************************************************************************************************************************************************************************************
[WARNING]: Host 'nfs1' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
ok: [nfs1]

TASK [Install NFS packages] ************************************************************************************************************************************************************************************************************************
ok: [nfs1]

TASK [Create filesystem on attached volume] ********************************************************************************************************************************************************************************************************
[ERROR]: Task failed: Module failed: Device /dev/vdb not found.
Origin: /Users/beasanssi/Desktop/thesis-project-eval-phase-2/ansible/nfs.yml:13:7

11         update_cache: true
12
13     - name: Create filesystem on attached volume
         ^ column 7

fatal: [nfs1]: FAILED! => {"changed": false, "msg": "Device /dev/vdb not found."}

PLAY RECAP *****************************************************************************************************************************************************************************************************************************************
nfs1                       : ok=2    changed=0    unreachable=0    failed=1    skipped=0    rescued=0    ignored=0   
```
Since I'm not allowed to create block storage I needed to remove this from the nfs.yml file in ansible directory. I did so and ran the ansible commands again.

```bash
PLAY [Configure NFS server] ************************************************************************************************************************************************************************************************************************

TASK [Gathering Facts] *****************************************************************************************************************************************************************************************************************************
[WARNING]: Host 'nfs1' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
ok: [nfs1]

TASK [Install NFS packages] ************************************************************************************************************************************************************************************************************************
ok: [nfs1]

TASK [Create NFS mount point directory] ************************************************************************************************************************************************************************************************************
changed: [nfs1]

TASK [Create shared export directory] **************************************************************************************************************************************************************************************************************
changed: [nfs1]

TASK [Seed shared content] *************************************************************************************************************************************************************************************************************************
changed: [nfs1]

TASK [Configure NFS exports] ***********************************************************************************************************************************************************************************************************************
changed: [nfs1]

TASK [Ensure NFS service is enabled and running] ***************************************************************************************************************************************************************************************************
ok: [nfs1]

TASK [Export NFS shares] ***************************************************************************************************************************************************************************************************************************
ok: [nfs1]

RUNNING HANDLER [Restart NFS] **********************************************************************************************************************************************************************************************************************
changed: [nfs1]

PLAY [Configure web servers] ***********************************************************************************************************************************************************************************************************************

TASK [Gathering Facts] *****************************************************************************************************************************************************************************************************************************
[WARNING]: Host 'web2' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
ok: [web2]
[WARNING]: Host 'web1' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
ok: [web1]

TASK [Install nginx and NFS client] ****************************************************************************************************************************************************************************************************************
changed: [web2]
changed: [web1]

TASK [Ensure web mount path exists] ****************************************************************************************************************************************************************************************************************
ok: [web1]
ok: [web2]

TASK [Mount NFS shared directory] ******************************************************************************************************************************************************************************************************************
[WARNING]: Deprecation warnings can be disabled by setting `deprecation_warnings=False` in ansible.cfg.
[DEPRECATION WARNING]: Passing `warnings` to `exit_json` or `fail_json` is deprecated. This feature will be removed from ansible-core version 2.23. Use `AnsibleModule.warn` instead.
changed: [web2]
changed: [web1]

TASK [Ensure nginx is enabled and started] *********************************************************************************************************************************************************************************************************
ok: [web2]
ok: [web1]

PLAY [Configure load balancer] *********************************************************************************************************************************************************************************************************************

TASK [Gathering Facts] *****************************************************************************************************************************************************************************************************************************
[WARNING]: Host 'lb1' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
ok: [lb1]

TASK [Install nginx] *******************************************************************************************************************************************************************************************************************************
changed: [lb1]

TASK [Configure nginx as reverse proxy with round-robin] *******************************************************************************************************************************************************************************************
changed: [lb1]

TASK [Ensure nginx is enabled and started] *********************************************************************************************************************************************************************************************************
ok: [lb1]

RUNNING HANDLER [Restart nginx] ********************************************************************************************************************************************************************************************************************
changed: [lb1]

PLAY RECAP *****************************************************************************************************************************************************************************************************************************************
lb1                        : ok=5    changed=3    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0   
nfs1                       : ok=9    changed=5    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0   
web1                       : ok=5    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0   
web2                       : ok=5    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0   
```

```bash
[WARNING]: Host 'lb1' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
lb1 | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3.12"
    },
    "changed": false,
    "ping": "pong"
}
[WARNING]: Host 'web2' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
web2 | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3.12"
    },
    "changed": false,
    "ping": "pong"
}
[WARNING]: Host 'web1' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
web1 | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3.12"
    },
    "changed": false,
    "ping": "pong"
}
[WARNING]: Host 'nfs1' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
nfs1 | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3.12"
    },
    "changed": false,
    "ping": "pong"
}
```

It worked! But when trying on the browser I noticed I only got to the Nginx page. This was because of this variable:

```bash
web_mount_path        = "/usr/share/nginx/html"
```

So I updated this to this instead:

```bash
web_mount_path = "/var/www/html"
```

And tried running the terraform and ansible commands again. They all passed, so I tried the floating IP on the browser and it was still rendering nginx. I tried updating this _ansible/group_vars/all.yml_ since it still had nginx in it:

```bash
nfs_mount_device: '/dev/vdb'
nfs_filesystem_type: 'ext4'
nfs_mount_point: '/srv/nfs'
nfs_export_path: '/srv/nfs/shared'
web_mount_path: '/usr/share/nginx/html'
```

Gpt also said I needed to remove old mounts by running this command:

```bash
ansible web -i inventory.ini -b -m mount -a "path=/usr/share/nginx/html state=absent"
```
It didn't work:

```bash
[WARNING]: Host 'web1' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
[ERROR]: Task failed: Module failed: Error rmdir /usr/share/nginx/html: [Errno 39] Directory not empty: '/usr/share/nginx/html'
Origin: <adhoc 'mount' task>

{'action': 'mount', 'args': {'path': '/usr/share/nginx/html', 'state': 'absent'}, 'timeout': 0, 'async_val': 0, [...]

web1 | FAILED! => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3.12"
    },
    "changed": false,
    "msg": "Error rmdir /usr/share/nginx/html: [Errno 39] Directory not empty: '/usr/share/nginx/html'"
}
[WARNING]: Host 'web2' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
web2 | FAILED! => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3.12"
    },
    "changed": false,
    "msg": "Error rmdir /usr/share/nginx/html: [Errno 39] Directory not empty: '/usr/share/nginx/html'"
}
```

so i tried this command instead:

```bash
ansible web -i inventory.ini -b -m mount -a "path=/usr/share/nginx/html state=unmounted"
```

and this command:

```bash
ansible web -i inventory.ini -b -m mount -a "path=/usr/share/nginx/html state=absent_from_fstab"
```

I checked to see if it worked by running:

```bash
ansible web -i inventory.ini -m shell -a "mount | grep nfs || true"
```

This gave me:

```bash
[WARNING]: Host 'web2' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
web2 | CHANGED | rc=0 >>

[WARNING]: Host 'web1' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
web1 | CHANGED | rc=0 >>
```

It changed without any errors. I then ran ansible playbook again:

```bash
ANSIBLE_HOST_KEY_CHECKING=False ansible-playbook -i inventory.ini site.yml
```

And checked if the new mount was correct:

```bash
ansible web -i inventory.ini -m shell -a "mount | grep nfs"
```

It gave:

```bash
ansible web -i inventory.ini -m shell -a "mount | grep nfs"
[WARNING]: Host 'web1' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
web1 | CHANGED | rc=0 >>
10.10.0.215:/srv/nfs/shared on /var/www/html type nfs4 (rw,relatime,vers=4.2,rsize=131072,wsize=131072,namlen=255,hard,proto=tcp,timeo=600,retrans=2,sec=sys,clientaddr=10.10.0.152,local_lock=none,addr=10.10.0.215)
[WARNING]: Host 'web2' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
web2 | CHANGED | rc=0 >>
10.10.0.215:/srv/nfs/shared on /var/www/html type nfs4 (rw,relatime,vers=4.2,rsize=131072,wsize=131072,namlen=255,hard,proto=tcp,timeo=600,retrans=2,sec=sys,clientaddr=10.10.0.31,local_lock=none,addr=10.10.0.215)
```

NFS was now mounted correctly. I tried the browser again. It worked!

**10:**

When pushing my commits i realized that the pipeline was failing:

```bash
Initializing the backend...
╷
│ Error: Backend configuration changed
│ 
│ A change in the backend configuration has been detected, which may require
│ migrating existing state.
│ 
│ If you wish to attempt automatic migration of the state, use "terraform
│ init -migrate-state".
│ If you wish to store the current configuration with no changes to the
│ state, use "terraform init -reconfigure".
╵
Cleaning up project directory and file based variables 00:00
ERROR: Job failed: exit code 1
```

It was failing on _terraform init_. I changed the command to the same one I was using in the terminal _terraform init -reconfigure_ and pushed the changes to see if it worked.

**11:**

```bash
Running with gitlab-runner 18.8.0 (9ffb4aa0)
  on glr1-shared 6My_Never, system ID: s_bf30e2dd4e22
Resolving secrets
Preparing the "docker" executor 00:02
Using Docker executor with image hashicorp/terraform:1.6.6 ...
Using effective pull policy of [if-not-present] for container hashicorp/terraform:1.6.6
Using locally found image version due to "if-not-present" pull policy
Using docker image sha256:b6292d46186976b6f8b9892caf966af22291844596053433789b1933533270c6 for hashicorp/terraform:1.6.6 with digest hashicorp/terraform@sha256:9a42ea97ea25b363f4c65be25b9ca52b1e511ea5bf7d56050a506ad2daa7af9d ...
Preparing environment 00:01
Using effective pull policy of [if-not-present] for container sha256:b0b181822a2da0d7e0c986067cb6f140a6638bfa6593ecf71854b0378318883c
Running on runner-6mynever-project-59540-concurrent-0 via glr1-shared...
Getting source from Git repository 00:02
Gitaly correlation ID: 01KQC8W5ARAQ3B5ZN8HW52FJYE
Fetching changes with git depth set to 20...
Initialized empty Git repository in /builds/bs222eh/thesis-project-eval-phase-2/.git/
Created fresh repository.
Checking out 5e555081 as detached HEAD (ref is experiment-4-gpt-rag)...
Skipping Git submodules setup
Executing "step_script" stage of the job script 00:01
Using effective pull policy of [if-not-present] for container hashicorp/terraform:1.6.6
Using docker image sha256:b6292d46186976b6f8b9892caf966af22291844596053433789b1933533270c6 for hashicorp/terraform:1.6.6 with digest hashicorp/terraform@sha256:9a42ea97ea25b363f4c65be25b9ca52b1e511ea5bf7d56050a506ad2daa7af9d ...
$ cd "$TF_ROOT"
$ terraform init -reconfigure -backend-config="address=${TF_HTTP_ADDRESS}" -backend-config="lock_address=${TF_HTTP_LOCK_ADDRESS}" -backend-config="unlock_address=${TF_HTTP_UNLOCK_ADDRESS}" -backend-config="username=${TF_HTTP_USERNAME}" -backend-config="password=${TF_HTTP_PASSWORD}" -backend-config="lock_method=POST" -backend-config="unlock_method=DELETE" -backend-config="retry_wait_min=5"
Initializing the backend...
╷
│ Error: address must be HTTP or HTTPS
│ 
│ 
╵
Cleaning up project directory and file based variables 00:01
ERROR: Job failed: exit code 1
```

The variable __TF_HTTP_ADDRESS__ was not being correctly read even though I added it to the gitlab variables as instructed. This was because my branch was not protected, but the variables were, according to GPT. So I updated the rules of the branch and added a debug in the CI/CD to see if it was working before init.

**12:**

```bash
Running with gitlab-runner 18.8.0 (9ffb4aa0)
  on glr1-shared 6My_Never, system ID: s_bf30e2dd4e22
Resolving secrets
Preparing the "docker" executor 00:01
Using Docker executor with image hashicorp/terraform:1.6.6 ...
Using effective pull policy of [if-not-present] for container hashicorp/terraform:1.6.6
Using locally found image version due to "if-not-present" pull policy
Using docker image sha256:b6292d46186976b6f8b9892caf966af22291844596053433789b1933533270c6 for hashicorp/terraform:1.6.6 with digest hashicorp/terraform@sha256:9a42ea97ea25b363f4c65be25b9ca52b1e511ea5bf7d56050a506ad2daa7af9d ...
Preparing environment 00:01
Using effective pull policy of [if-not-present] for container sha256:b0b181822a2da0d7e0c986067cb6f140a6638bfa6593ecf71854b0378318883c
Running on runner-6mynever-project-59540-concurrent-0 via glr1-shared...
Getting source from Git repository 00:03
Gitaly correlation ID: 01KQCANDNHFGDW8139AMN2EPYD
Fetching changes with git depth set to 20...
Initialized empty Git repository in /builds/bs222eh/thesis-project-eval-phase-2/.git/
Created fresh repository.
Checking out 9e6935f7 as detached HEAD (ref is experiment-4-gpt-rag)...
Skipping Git submodules setup
Executing "step_script" stage of the job script 00:11
Using effective pull policy of [if-not-present] for container hashicorp/terraform:1.6.6
Using docker image sha256:b6292d46186976b6f8b9892caf966af22291844596053433789b1933533270c6 for hashicorp/terraform:1.6.6 with digest hashicorp/terraform@sha256:9a42ea97ea25b363f4c65be25b9ca52b1e511ea5bf7d56050a506ad2daa7af9d ...
$ cd "$TF_ROOT"
$ test -n "$TF_HTTP_ADDRESS" || (echo "TF_HTTP_ADDRESS is empty" && exit 1)
$ echo "TF_HTTP_ADDRESS starts with: $(echo "$TF_HTTP_ADDRESS" | cut -c1-8)"
TF_HTTP_ADDRESS starts with: https://
$ echo "TF_HTTP_ADDRESS length: ${#TF_HTTP_ADDRESS}"
TF_HTTP_ADDRESS length: 66
$ test -n "$TF_HTTP_LOCK_ADDRESS" || (echo "TF_HTTP_LOCK_ADDRESS is empty" && exit 1)
$ test -n "$TF_HTTP_UNLOCK_ADDRESS" || (echo "TF_HTTP_UNLOCK_ADDRESS is empty" && exit 1)
$ terraform init -reconfigure # collapsed multi-line command
Initializing the backend...
Successfully configured the backend "http"! Terraform will automatically
use this backend unless the backend configuration changes.
Initializing provider plugins...
- Reusing previous version of hashicorp/local from the dependency lock file
- Reusing previous version of terraform-provider-openstack/openstack from the dependency lock file
- Installing hashicorp/local v2.8.0...
- Installed hashicorp/local v2.8.0 (signed by HashiCorp)
- Installing terraform-provider-openstack/openstack v1.54.1...
- Installed terraform-provider-openstack/openstack v1.54.1 (self-signed, key ID 4F80527A391BEFD2)
Partner and community providers are signed by their developers.
If you'd like to know more about provider signing, you can read about it here:
https://www.terraform.io/docs/cli/plugins/signing.html
Terraform has made some changes to the provider dependency selections recorded
in the .terraform.lock.hcl file. Review those changes and commit them to your
version control system if they represent changes you intended to make.
Terraform has been successfully initialized!
/bin/sh: eval: line 193: -backend-config=address=[MASKED]: not found
Cleaning up project directory and file based variables 00:01
ERROR: Job failed: exit code 127
```

The variables were now working, but the syntax in the CI/CD file was not correct. So I ran the terraform init command in one row instead of divided as it was in the instructions. I pushed the changed to see if this solved the problem.

```bash
Running with gitlab-runner 18.8.0 (9ffb4aa0)
  on glr3-shared VWMW_ysqt, system ID: s_bf30e2dd4e22
Resolving secrets
Preparing the "docker" executor 00:02
Using Docker executor with image hashicorp/terraform:1.6.6 ...
Using effective pull policy of [if-not-present] for container hashicorp/terraform:1.6.6
Using locally found image version due to "if-not-present" pull policy
Using docker image sha256:b6292d46186976b6f8b9892caf966af22291844596053433789b1933533270c6 for hashicorp/terraform:1.6.6 with digest hashicorp/terraform@sha256:9a42ea97ea25b363f4c65be25b9ca52b1e511ea5bf7d56050a506ad2daa7af9d ...
Preparing environment 00:01
Using effective pull policy of [if-not-present] for container sha256:6c93b5c79d9935d60f4c3f7c8fd308e3eee6c57a891f43e2fe58082092e31d3e
Running on runner-vwmwysqt-project-59540-concurrent-0 via glr3-shared...
Getting source from Git repository 00:09
Gitaly correlation ID: 01KQCAZEQ286F1MGGH82FX6JA4
Fetching changes with git depth set to 20...
Initialized empty Git repository in /builds/bs222eh/thesis-project-eval-phase-2/.git/
Created fresh repository.
Checking out ea15ef0a as detached HEAD (ref is experiment-4-gpt-rag)...
Skipping Git submodules setup
Executing "step_script" stage of the job script 00:09
Using effective pull policy of [if-not-present] for container hashicorp/terraform:1.6.6
Using docker image sha256:b6292d46186976b6f8b9892caf966af22291844596053433789b1933533270c6 for hashicorp/terraform:1.6.6 with digest hashicorp/terraform@sha256:9a42ea97ea25b363f4c65be25b9ca52b1e511ea5bf7d56050a506ad2daa7af9d ...
$ cd "$TF_ROOT"
$ test -n "$TF_HTTP_ADDRESS" || (echo "TF_HTTP_ADDRESS is empty" && exit 1)
$ echo "TF_HTTP_ADDRESS starts with: $(echo "$TF_HTTP_ADDRESS" | cut -c1-8)"
TF_HTTP_ADDRESS starts with: https://
$ echo "TF_HTTP_ADDRESS length: ${#TF_HTTP_ADDRESS}"
TF_HTTP_ADDRESS length: 66
$ test -n "$TF_HTTP_LOCK_ADDRESS" || (echo "TF_HTTP_LOCK_ADDRESS is empty" && exit 1)
$ test -n "$TF_HTTP_UNLOCK_ADDRESS" || (echo "TF_HTTP_UNLOCK_ADDRESS is empty" && exit 1)
$ terraform init -reconfigure -backend-config="address=${TF_HTTP_ADDRESS}" -backend-config="lock_address=${TF_HTTP_LOCK_ADDRESS}" -backend-config="unlock_address=${TF_HTTP_UNLOCK_ADDRESS}" -backend-config="username=${TF_HTTP_USERNAME}" -backend-config="password=${TF_HTTP_PASSWORD}" -backend-config="lock_method=POST" -backend-config="unlock_method=DELETE" -backend-config="retry_wait_min=5"
Initializing the backend...
Successfully configured the backend "http"! Terraform will automatically
use this backend unless the backend configuration changes.
Initializing provider plugins...
- Reusing previous version of terraform-provider-openstack/openstack from the dependency lock file
- Reusing previous version of hashicorp/local from the dependency lock file
- Installing terraform-provider-openstack/openstack v1.54.1...
- Installed terraform-provider-openstack/openstack v1.54.1 (self-signed, key ID 4F80527A391BEFD2)
- Installing hashicorp/local v2.8.0...
- Installed hashicorp/local v2.8.0 (signed by HashiCorp)
Partner and community providers are signed by their developers.
If you'd like to know more about provider signing, you can read about it here:
https://www.terraform.io/docs/cli/plugins/signing.html
Terraform has made some changes to the provider dependency selections recorded
in the .terraform.lock.hcl file. Review those changes and commit them to your
version control system if they represent changes you intended to make.
Terraform has been successfully initialized!
$ terraform validate
Success! The configuration is valid.
Cleaning up project directory and file based variables 00:01
Job succeeded
```

The pipeline was working!
