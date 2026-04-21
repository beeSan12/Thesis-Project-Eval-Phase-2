output "webserver1_private_ip" {
  description = "Private IP of webserver1"
  value       = openstack_compute_instance_v2.webserver1.access_ip_v4
}

output "webserver2_private_ip" {
  description = "Private IP of webserver2"
  value       = openstack_compute_instance_v2.webserver2.access_ip_v4
}

output "loadbalancer_private_ip" {
  description = "Private IP of the load balancer"
  value       = openstack_compute_instance_v2.loadbalancer.access_ip_v4
}

output "webserver1_floating_ip" {
  description = "Floating IP of webserver1 (SSH access)"
  value       = openstack_networking_floatingip_v2.webserver1_fip.address
}

output "webserver2_floating_ip" {
  description = "Floating IP of webserver2 (SSH access)"
  value       = openstack_networking_floatingip_v2.webserver2_fip.address
}

output "loadbalancer_floating_ip" {
  description = "Floating IP of the load balancer"
  value       = openstack_networking_floatingip_v2.lb_fip.address
}

output "webserver_port" {
  description = "Port web servers listen on"
  value       = var.webserver_port
}

output "lb_port" {
  description = "Port the load balancer listens on"
  value       = var.lb_port
}

output "lb_url" {
  description = "URL to access the load-balanced application"
  value       = "http://${openstack_networking_floatingip_v2.lb_fip.address}:${var.lb_port}"
}

output "ansible_private_key_path" {
  value = var.private_key_path
}

output "ansible_user" {
  value = var.ansible_user
}