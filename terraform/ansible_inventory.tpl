[web]
%{ for idx, host in web_hosts ~}
web${idx + 1} ansible_host=${host} private_ip=${web_private_ips[idx]}
%{ endfor ~}

[lb]
lb1 ansible_host=${lb_host} private_ip=${lb_private_ip}

[nfs]
nfs1 ansible_host=${nfs_host} private_ip=${nfs_private_ip}

[all:vars]
ansible_user=${ansible_user}
ansible_ssh_private_key_file=${private_key_path}
nfs_server_ip=${nfs_private_ip}
nfs_export_path=${nfs_export_path}
web_mount_path=${web_mount_path}