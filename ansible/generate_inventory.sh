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

cat > ansible/inventory.ini <<EOF
[webservers]
webserver1 ansible_host=${WS1_FIP} private_ip=${WS1_PRIV} server_id=1
webserver2 ansible_host=${WS2_FIP} private_ip=${WS2_PRIV} server_id=2

[loadbalancer]
loadbalancer ansible_host=${LB_FIP} webserver1_private_ip=${WS1_PRIV} webserver2_private_ip=${WS2_PRIV}
EOF

echo "Inventory written to ansible/inventory.ini"