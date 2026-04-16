[webservers]
web-server ansible_host=${server_ip} ansible_user=${ssh_user} ansible_ssh_private_key_file=${private_key_path}

[webservers:vars]
ansible_ssh_common_args='-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null'