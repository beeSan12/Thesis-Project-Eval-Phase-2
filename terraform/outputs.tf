output "instance_name" {
  description = "Name of the provisioned instance"
  value       = openstack_compute_instance_v2.web_server.name
}

output "instance_id" {
  description = "OpenStack ID of the instance"
  value       = openstack_compute_instance_v2.web_server.id
}

output "floating_ip" {
  description = "Public floating IP address of the web server"
  value       = openstack_networking_floatingip_v2.web_fip.address
}

output "security_group_id" {
  description = "ID of the security group"
  value       = openstack_networking_secgroup_v2.web_sg.id
}

output "web_url" {
  description = "URL to access the web server"
  value       = "http://${openstack_networking_floatingip_v2.web_fip.address}"
}

output "ssh_command" {
  description = "SSH command to connect to the instance"
  value       = "ssh -i ${var.private_key_path} ${var.ssh_user}@${openstack_networking_floatingip_v2.web_fip.address}"
}