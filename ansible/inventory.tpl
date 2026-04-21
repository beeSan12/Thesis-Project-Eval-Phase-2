# The load balancer is reachable publicly, so Ansible can SSH to it directly.
[loadbalancers]
${lb_name} ansible_host=${lb_public_ip} private_ip=${lb_private_ip}

# The web servers only have private addresses.
# We tell Ansible to reach them through the load balancer using SSH ProxyJump.
[web]
${web1_name} ansible_host=${web1_ip} ansible_ssh_common_args='-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ProxyCommand="ssh -i ${private_key} -W %h:%p ${ssh_user}@${lb_public_ip}"'
${web2_name} ansible_host=${web2_ip} ansible_ssh_common_args='-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ProxyCommand="ssh -i ${private_key} -W %h:%p ${ssh_user}@${lb_public_ip}"'

[all:vars]
ansible_user=${ssh_user}
ansible_ssh_private_key_file=${private_key}
ansible_python_interpreter=/usr/bin/python3

# Ports are passed from Terraform so the same values are reused consistently.
web_port=${web_port}
lb_port=${lb_port}