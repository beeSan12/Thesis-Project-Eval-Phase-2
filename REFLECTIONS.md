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

I proceeded to continue with the next step in the instruction.

```bash
```