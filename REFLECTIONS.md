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

