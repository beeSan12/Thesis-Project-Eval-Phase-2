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

```bash
[WARNING]: Host 'webserver1' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
webserver1 | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3.12"
    },
    "changed": false,
    "ping": "pong"
}
[WARNING]: Host 'webserver2' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
webserver2 | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3.12"
    },
    "changed": false,
    "ping": "pong"
}
[WARNING]: Host 'loadbalancer' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
loadbalancer | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3.12"
    },
    "changed": false,
    "ping": "pong"
}
```

The connection seemed to be working so I proceeded with the next step, which was running the playbook:

```bash
ansible-playbook -i inventory.ini playbook.yml
```

**2:**

```bash


PLAY [Configure Web Servers] ************************************************************************************************************************************************************************************************************************

TASK [Gathering Facts] ******************************************************************************************************************************************************************************************************************************
[WARNING]: Host 'webserver2' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
ok: [webserver2]
[WARNING]: Host 'webserver1' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
ok: [webserver1]

TASK [webserver : Update apt cache] *****************************************************************************************************************************************************************************************************************
changed: [webserver1]
changed: [webserver2]

TASK [webserver : Install nginx] ********************************************************************************************************************************************************************************************************************
changed: [webserver2]
changed: [webserver1]

TASK [webserver : Remove default nginx site] ********************************************************************************************************************************************************************************************************
changed: [webserver2]
changed: [webserver1]

TASK [webserver : Deploy nginx virtual host configuration] ******************************************************************************************************************************************************************************************
[ERROR]: Task failed: 'webserver_port' is undefined

Task failed.
Origin: /Users/beasanssi/Desktop/thesis-project-eval-phase-2/ansible/roles/webserver/tasks/main.yml:18:3

16   notify: Reload nginx
17
18 - name: Deploy nginx virtual host configuration
     ^ column 3

<<< caused by >>>

'webserver_port' is undefined
Origin: /Users/beasanssi/Desktop/thesis-project-eval-phase-2/ansible/roles/webserver/templates/nginx-webserver.conf.j2

fatal: [webserver1]: FAILED! => {"changed": false, "msg": "Task failed: 'webserver_port' is undefined"}
fatal: [webserver2]: FAILED! => {"changed": false, "msg": "Task failed: 'webserver_port' is undefined"}

PLAY RECAP ******************************************************************************************************************************************************************************************************************************************
webserver1                 : ok=4    changed=3    unreachable=0    failed=1    skipped=0    rescued=0    ignored=0   
webserver2                 : ok=4    changed=3    unreachable=0    failed=1    skipped=0    rescued=0    ignored=0   
```

I tried with adding the webserver and port variable in my generate inventory file to see if it solved the issue.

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
WEB_SERVER_PORT=$(terraform -chdir="$TERRAFORM_DIR" output -raw web_server_port)
LB_PORT=$(terraform -chdir="$TERRAFORM_DIR" output -raw lb_port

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
webserver_port=${WEB_SERVER_PORT}
ls_port=${LB_PORT}
EOF

echo "Inventory written to ansible/inventory.ini"
```

They were already included in the ouput file and the variables, so I didn't need to change anything there. I ran terraform apply again and then generated the invenory file.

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

Running the connection test gave this output:

```bash
beasanssi@MacBook-Air-som-tillhor-Bea ansible % ansible -i inventory.ini all -m ping

[WARNING]: Host 'webserver1' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
webserver1 | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3.12"
    },
    "changed": false,
    "ping": "pong"
}
[WARNING]: Host 'webserver2' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
webserver2 | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3.12"
    },
    "changed": false,
    "ping": "pong"
}
[WARNING]: Host 'loadbalancer' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
loadbalancer | SUCCESS => {
    "ansible_facts": {
        "discovered_interpreter_python": "/usr/bin/python3.12"
    },
    "changed": false,
    "ping": "pong"
}
```

So I proceeded with running the playbook.

```bash
beasanssi@MacBook-Air-som-tillhor-Bea ansible % ansible-playbook -i inventory.ini playbook.yml


PLAY [Configure Web Servers] ************************************************************************************************************************************************************************************************************************

TASK [Gathering Facts] ******************************************************************************************************************************************************************************************************************************
[WARNING]: Host 'webserver1' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
ok: [webserver1]
[WARNING]: Host 'webserver2' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
ok: [webserver2]

TASK [webserver : Update apt cache] *****************************************************************************************************************************************************************************************************************
ok: [webserver2]
ok: [webserver1]

TASK [webserver : Install nginx] ********************************************************************************************************************************************************************************************************************
ok: [webserver1]
ok: [webserver2]

TASK [webserver : Remove default nginx site] ********************************************************************************************************************************************************************************************************
ok: [webserver2]
ok: [webserver1]

TASK [webserver : Deploy nginx virtual host configuration] ******************************************************************************************************************************************************************************************
ok: [webserver2]
ok: [webserver1]

TASK [webserver : Enable nginx virtual host] ********************************************************************************************************************************************************************************************************
ok: [webserver1]
ok: [webserver2]

TASK [webserver : Create web root directory] ********************************************************************************************************************************************************************************************************
ok: [webserver1]
ok: [webserver2]

TASK [webserver : Deploy index.html identifying this server] ****************************************************************************************************************************************************************************************
ok: [webserver2]
ok: [webserver1]

TASK [webserver : Ensure nginx is started and enabled] **********************************************************************************************************************************************************************************************
ok: [webserver1]
ok: [webserver2]

PLAY [Configure Load Balancer] **********************************************************************************************************************************************************************************************************************

TASK [Gathering Facts] ******************************************************************************************************************************************************************************************************************************
[WARNING]: Host 'loadbalancer' is using the discovered Python interpreter at '/usr/bin/python3.12', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
ok: [loadbalancer]

TASK [loadbalancer : Update apt cache] **************************************************************************************************************************************************************************************************************
ok: [loadbalancer]

TASK [loadbalancer : Install nginx] *****************************************************************************************************************************************************************************************************************
ok: [loadbalancer]

TASK [loadbalancer : Remove default nginx site] *****************************************************************************************************************************************************************************************************
ok: [loadbalancer]

TASK [loadbalancer : Deploy nginx load balancer configuration] **************************************************************************************************************************************************************************************
changed: [loadbalancer]

TASK [loadbalancer : Enable load balancer site] *****************************************************************************************************************************************************************************************************
changed: [loadbalancer]

TASK [loadbalancer : Ensure nginx is started and enabled] *******************************************************************************************************************************************************************************************
ok: [loadbalancer]

RUNNING HANDLER [loadbalancer : Reload nginx] *******************************************************************************************************************************************************************************************************
changed: [loadbalancer]

PLAY RECAP ******************************************************************************************************************************************************************************************************************************************
loadbalancer               : ok=8    changed=3    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0   
webserver1                 : ok=9    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0   
webserver2                 : ok=9    changed=0    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0   
```

The playbook worked. Next I proceeded with testing the ip on the browser. That worked so I proceeded with the next step in the instructions which were verifying the loadbalancing running this:

```bash
LB_URL=$(terraform -chdir=../terraform output -raw lb_url)
echo "Load Balancer URL: $LB_URL"

# Send multiple requests — you should see responses alternating between servers
for i in $(seq 1 6); do
    echo "--- Request $i ---"
    curl -s "$LB_URL"
    echo ""
done
```

The output from this was:

```bash
LB_URL=$(terraform -chdir=../terraform output -raw lb_url)
echo "Load Balancer URL: $LB_URL"

# Send multiple requests — you should see responses alternating between servers
for i in $(seq 1 6); do
    echo "--- Request $i ---"
    curl -s "$LB_URL"
    echo ""
done
Load Balancer URL: http://194.47.170.112:8082
zsh: command not found: #
--- Request 1 ---
<!DOCTYPE html>
<html>
  <head>
    <title>webserver2</title>
  </head>
  <body>
    <h1>Hello from webserver2!</h1>
    <p>Server ID: 2</p>
    <p>Private IP: 10.0.1.238</p>
    <p>Listening on port: 80</p>
  </body>
</html>
--- Request 2 ---
<!DOCTYPE html>
<html>
  <head>
    <title>webserver1</title>
  </head>
  <body>
    <h1>Hello from webserver1!</h1>
    <p>Server ID: 1</p>
    <p>Private IP: 10.0.1.127</p>
    <p>Listening on port: 80</p>
  </body>
</html>
--- Request 3 ---
<!DOCTYPE html>
<html>
  <head>
    <title>webserver2</title>
  </head>
  <body>
    <h1>Hello from webserver2!</h1>
    <p>Server ID: 2</p>
    <p>Private IP: 10.0.1.238</p>
    <p>Listening on port: 80</p>
  </body>
</html>
--- Request 4 ---
<!DOCTYPE html>
<html>
  <head>
    <title>webserver1</title>
  </head>
  <body>
    <h1>Hello from webserver1!</h1>
    <p>Server ID: 1</p>
    <p>Private IP: 10.0.1.127</p>
    <p>Listening on port: 80</p>
  </body>
</html>
--- Request 5 ---
<!DOCTYPE html>
<html>
  <head>
    <title>webserver2</title>
  </head>
  <body>
    <h1>Hello from webserver2!</h1>
    <p>Server ID: 2</p>
    <p>Private IP: 10.0.1.238</p>
    <p>Listening on port: 80</p>
  </body>
</html>
--- Request 6 ---
<!DOCTYPE html>
<html>
  <head>
    <title>webserver1</title>
  </head>
  <body>
    <h1>Hello from webserver1!</h1>
    <p>Server ID: 1</p>
    <p>Private IP: 10.0.1.127</p>
    <p>Listening on port: 80</p>
  </body>
</html>
```

I then did the next step which was varifying the security constraints:

**4:**

```bash
# Get IPs
WS1_FIP=$(terraform -chdir=terraform output -raw webserver1_floating_ip)
LB_FIP=$(terraform -chdir=terraform output -raw loadbalancer_floating_ip)

# This should FAIL (web server port 80 not accessible externally)
curl -s --connect-timeout 5 "http://${WS1_FIP}:80" && echo "FAIL: WS is externally accessible!" || echo "PASS: WS port 80 blocked from external"

# This should FAIL (LB port 80 not exposed)
curl -s --connect-timeout 5 "http://${LB_FIP}:80" && echo "FAIL: LB port 80 is accessible!" || echo "PASS: LB port 80 blocked"

# This should SUCCEED (LB port 8082 is open)
curl -s --connect-timeout 5 "http://${LB_FIP}:8082" && echo "PASS: LB port 8082 accessible" || echo "FAIL: LB port 8082 not accessible"

# SSH should work on all instances
ssh -o ConnectTimeout=5 ubuntu@${WS1_FIP} "echo 'SSH to webserver1 OK'"
ssh -o ConnectTimeout=5 ubuntu@${LB_FIP} "echo 'SSH to loadbalancer OK'"
```

Everything passed! 
