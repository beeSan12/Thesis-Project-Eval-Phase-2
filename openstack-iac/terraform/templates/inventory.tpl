[webservers]
%{ for name, ip in servers ~}
${name} ansible_host=${ip} ansible_user=${ssh_user} ansible_ssh_private_key_file=${ssh_key_path} server_content=${server_content[name]}
%{ endfor ~}

[webservers:vars]
ansible_ssh_common_args='-o StrictHostKeyChecking=no'
