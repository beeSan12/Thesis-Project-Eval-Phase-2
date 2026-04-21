# Reflections

## Issues

I started by adding all the generated files in the given structure. In the instructions it said that OpenStack credentials are needed as prerequisites, and these are located in my rc file. So I chose to source it. Then I updated the variables to align with my OpenStack and what I need. No gitignore was generated so I added it manually and added my tfvars file there along with other files. Then I proceeded with the next step in the instructions, which were running:

```bash
# Initialize Terraform
terraform init

# Review the execution plan
terraform plan

# Apply the configuration
terraform apply -auto-approve
```

It was executable right away!

```bash
Apply complete! Resources: 23 added, 0 changed, 0 destroyed.

Outputs:

lb_port = 8082
lb_url = "http://194.47.170.112:8082"
loadbalancer_floating_ip = "194.47.170.112"
loadbalancer_private_ip = "10.0.1.95"
webserver1_floating_ip = "194.47.170.232"
webserver1_private_ip = "10.0.1.127"
webserver2_floating_ip = "194.47.170.136"
webserver2_private_ip = "10.0.1.238"
webserver_port = 80
```

I then followed the next step which was generating the ansible inventory, then I checked if it looked correct with __cat ansible/inventory.ini__

```bash
[webservers]
webserver1 ansible_host=194.47.170.232 private_ip=10.0.1.127 server_id=1
webserver2 ansible_host=194.47.170.136 private_ip=10.0.1.238 server_id=2

[loadbalancer]
loadbalancer ansible_host=194.47.170.112 webserver1_private_ip=10.0.1.127 webserver2_private_ip=10.0.1.238
```

**1:**

```bash

```

```bash
```

**2:**

```bash
```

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

