# -----------------------------------------------------------------------------
# outputs.tf - Expose instance IPs and inventory location
# -----------------------------------------------------------------------------

output "instance_ips" {
  description = "Map of server name to assigned IP address"
  value       = { for k, v in openstack_compute_instance_v2.web : k => v.access_ip_v4 }
}

output "floating_ips" {
  description = "Map of server name to assigned floating IP (if any)"
  value       = { for k, v in openstack_compute_instance_v2.web : k => v.access_ip_v4 }
}

output "inventory_file" {
  description = "Path to the generated Ansible inventory"
  value       = local_file.ansible_inventory.filename
}
