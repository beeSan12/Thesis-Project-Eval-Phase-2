output "server_ips" {
  description = "IP addresses of created servers"
  value = {
    for name, instance in openstack_compute_instance_v2.webservers :
    name => (instance.access_ip_v4 != "" ? instance.access_ip_v4 : instance.network[0].fixed_ip_v4)
  }
}

output "inventory_file" {
  description = "Path to generated Ansible inventory"
  value       = local_file.ansible_inventory.filename
}