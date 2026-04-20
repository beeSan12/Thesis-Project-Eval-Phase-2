output "webserver1_private_ip" {
  value = openstack_compute_instance_v2.web1.network[0].fixed_ip_v4
}

output "webserver2_private_ip" {
  value = openstack_compute_instance_v2.web2.network[0].fixed_ip_v4
}

output "loadbalancer_private_ip" {
  value = openstack_compute_instance_v2.lb.network[0].fixed_ip_v4
}

output "loadbalancer_public_ip" {
  value = openstack_networking_floatingip_v2.lb_fip.address
}

output "load_balancer_url" {
  value = "http://${openstack_networking_floatingip_v2.lb_fip.address}:${var.lb_http_port}"
}