# Outputs make it easier to inspect important values after apply.
output "loadbalancer_floating_ip" {
  description = "Public floating IP address of the load balancer"
  value       = openstack_networking_floatingip_v2.lb_fip.address
}

output "loadbalancer_private_ip" {
  description = "Private IP address of the load balancer"
  value       = openstack_compute_instance_v2.loadbalancer.network[0].fixed_ip_v4
}

output "webserver1_private_ip" {
  description = "Private IP address of webserver1"
  value       = openstack_compute_instance_v2.webserver1.network[0].fixed_ip_v4
}

output "webserver2_private_ip" {
  description = "Private IP address of webserver2"
  value       = openstack_compute_instance_v2.webserver2.network[0].fixed_ip_v4
}