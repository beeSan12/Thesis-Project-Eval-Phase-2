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