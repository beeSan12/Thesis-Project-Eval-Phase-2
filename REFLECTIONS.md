# Reflections

Started by setting up files in the generated structure. Also add GitLab CI/CD protected/masked variables before executing anything. After doing so I started running the commands in the instructions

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
