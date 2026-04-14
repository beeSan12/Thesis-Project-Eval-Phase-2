output "instance_name" {
  description = "Web server instance name"
  value       = openstack_compute_instance_v2.web.name
}

output "web_floating_ip" {
  description = "Floating IP address of the web server"
  value       = openstack_networking_floatingip_v2.web_fip.address
}

output "ansible_inventory_file" {
  description = "Generated Ansible inventory file"
  value       = local_file.ansible_inventory.filename
}