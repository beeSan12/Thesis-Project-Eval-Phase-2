
# Outputs are useful after "terraform apply" because they show important values
# that other tools or users may need.

 "instance_name" ">output "instance_name" {
  description = "Name of the created OpenStack instance."
  value       = openstack_compute_instance_v2.web.name
}

 "instance_id" ">output "instance_id" {
  description = "ID of the created OpenStack instance."
  value       = openstack_compute_instance_v2.web.id
}

 "floating_ip" ">output "floating_ip" {
  description = "Public floating IP assigned to the web server."
  value       = openstack_networking_floatingip_v2.web.address
}

 "ansible_inventory_file" ">output "ansible_inventory_file" {
  description = "Path to the generated Ansible inventory file."
  value       = local_file.ansible_inventory.filename
}

 "generated_web_content_file" ">output "generated_web_content_file" {
  description = "Path to the generated local HTML file that Ansible copies to the server."
  value       = local_file.web_content.filename
}