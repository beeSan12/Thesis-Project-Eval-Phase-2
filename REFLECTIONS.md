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

Next step was to test the connectivity by running

```bash
ansible -i inventory.ini all -m ping
```

**1:**

When testing the connectivity I ran into this error:

```bash
[WARNING]: Found both group and host with same name: loadbalancer
[ERROR]: Task failed: Failed to connect to the host via ssh: Host key verification failed.
Origin: <adhoc 'ping' task>

{'action': 'ping', 'args': {}, 'timeout': 0, 'async_val': 0, 'poll': 15}

webserver2 | UNREACHABLE! => {
    "changed": false,
    "msg": "Task failed: Failed to connect to the host via ssh: Host key verification failed.",
    "unreachable": true
}
webserver1 | UNREACHABLE! => {
    "changed": false,
    "msg": "Task failed: Failed to connect to the host via ssh: Host key verification failed.",
    "unreachable": true
}
loadbalancer | UNREACHABLE! => {
    "changed": false,
    "msg": "Task failed: Failed to connect to the host via ssh: Host key verification failed.",
    "unreachable": true
}
```

After discussing with GPT it suggested that I change the name of the loadbalancer to loadbalancers in the _generate_inventory.sh_ file, so I did. It also found that in the same file the private key is not used in the generation of the webserver outputs. So I added it. The file now looked like this:

```bash
#!/usr/bin/env bash
# Generate Ansible inventory from Terraform outputs.
# Run from the project root directory.

set -euo pipefail

TERRAFORM_DIR="./terraform"

WS1_FIP=$(terraform -chdir="$TERRAFORM_DIR" output -raw webserver1_floating_ip)
WS2_FIP=$(terraform -chdir="$TERRAFORM_DIR" output -raw webserver2_floating_ip)
LB_FIP=$(terraform -chdir="$TERRAFORM_DIR" output -raw loadbalancer_floating_ip)

WS1_PRIV=$(terraform -chdir="$TERRAFORM_DIR" output -raw webserver1_private_ip)
WS2_PRIV=$(terraform -chdir="$TERRAFORM_DIR" output -raw webserver2_private_ip)

ANSIBLE_USER=$(terraform -chdir="$TERRAFORM_DIR" output -raw ansible_user)
ANSIBLE_KEY=$(terraform -chdir="$TERRAFORM_DIR" output -raw ansible_private_key_path)

cat > ansible/inventory.ini <<EOF
[webservers]
webserver1 ansible_host=${WS1_FIP} private_ip=${WS1_PRIV} server_id=1
webserver2 ansible_host=${WS2_FIP} private_ip=${WS2_PRIV} server_id=2

[loadbalancers]
loadbalancer ansible_host=${LB_FIP} webserver1_private_ip=${WS1_PRIV} webserver2_private_ip=${WS2_PRIV}

[all:vars]
ansible_user=${ANSIBLE_USER}
ansible_ssh_private_key_file=${ANSIBLE_KEY}
ansible_ssh_common_args='-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null'
EOF

echo "Inventory written to ansible/inventory.ini"
```

And then I needed to add the variables __ansible_private_key_path__ and __ansible_user__ to the _outputs.tf_ so it now looked like this:

```bash
output "webserver1_private_ip" {
  description = "Private IP of webserver1"
  value       = openstack_compute_instance_v2.webserver1.access_ip_v4
}

output "webserver2_private_ip" {
  description = "Private IP of webserver2"
  value       = openstack_compute_instance_v2.webserver2.access_ip_v4
}

output "loadbalancer_private_ip" {
  description = "Private IP of the load balancer"
  value       = openstack_compute_instance_v2.loadbalancer.access_ip_v4
}

output "webserver1_floating_ip" {
  description = "Floating IP of webserver1 (SSH access)"
  value       = openstack_networking_floatingip_v2.webserver1_fip.address
}

output "webserver2_floating_ip" {
  description = "Floating IP of webserver2 (SSH access)"
  value       = openstack_networking_floatingip_v2.webserver2_fip.address
}

output "loadbalancer_floating_ip" {
  description = "Floating IP of the load balancer"
  value       = openstack_networking_floatingip_v2.lb_fip.address
}

output "webserver_port" {
  description = "Port web servers listen on"
  value       = var.webserver_port
}

output "lb_port" {
  description = "Port the load balancer listens on"
  value       = var.lb_port
}

output "lb_url" {
  description = "URL to access the load-balanced application"
  value       = "http://${openstack_networking_floatingip_v2.lb_fip.address}:${var.lb_port}"
}

output "ansible_private_key_path" {
  value = var.private_key_path
}

output "ansible_user" {
  value = var.ansible_user
}
```

I then ran terraform apply again:

```bash

Apply complete! Resources: 0 added, 0 changed, 0 destroyed.

Outputs:

ansible_private_key_path = "~/.ssh/keyfile"
ansible_user = "ubuntu"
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

The I proceeded with generating the ansible inventory again, before trying the connection.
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

