# ============================================================
# outputs.tf — Values Terraform displays after `apply`
#
# Outputs serve two purposes:
#   1. Show useful information to the operator
#   2. Share data between Terraform configurations (modules)
# ============================================================

output "webserver_ips" {
  description = "Map of webserver name to its floating IP address"
  value = {
    for key, ws in var.webservers :
    ws.name => openstack_networking_floatingip_v2.fip[key].address
  }
}

output "security_group_id" {
  description = "ID of the security group attached to the web servers"
  value       = openstack_networking_secgroup_v2.web_sg.id
}

output "security_group_name" {
  description = "Name of the security group (useful for debugging)"
  value       = openstack_networking_secgroup_v2.web_sg.name
}

output "inventory_file" {
  description = "Path to the auto-generated Ansible inventory file"
  value       = local_file.ansible_inventory.filename
}

# Quick-reference commands printed after apply
output "next_steps" {
  description = "Helpful commands to run after terraform apply"
  value       = <<-EOT

    ✅ Infrastructure provisioned! Next steps:

    1. Test SSH connectivity:
       cd ../ansible && ansible -i inventory.ini webservers -m ping

    2. Run the Ansible playbook:
       ansible-playbook -i inventory.ini playbook.yml

    3. Verify with curl:
       %{ for key, ws in var.webservers ~}
    curl http://${openstack_networking_floatingip_v2.fip[key].address}
       %{ endfor ~}
  EOT
}