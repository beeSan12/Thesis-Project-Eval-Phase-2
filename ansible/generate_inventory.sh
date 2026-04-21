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
WEB_SERVER_PORT=$(terraform -chdir="$TERRAFORM_DIR" output -raw webserver_port)
LB_PORT=$(terraform -chdir="$TERRAFORM_DIR" output -raw lb_port)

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
lb_port=${LB_PORT}
EOF

echo "Inventory written to ansible/inventory.ini"