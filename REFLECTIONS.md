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
```
**4:**
```bash
```

```bash
```

```bash
```


**5:**
```bash
```

```bash
```

```bash
```

```bash
```

```bash
```

```bash
```