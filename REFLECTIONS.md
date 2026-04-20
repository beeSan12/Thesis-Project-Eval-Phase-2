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

The _m1.small_ flavor does not exist so I checked the list running _openstack flavor list_ to choose a working flavor. I chose randomly (c1-r4-d40) and ran the commands again.

```bash

```

**3:**

```bash
```

```bash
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


**6:**

```bash
```

```bash
```

```bash
```