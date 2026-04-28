output "lb_public_ip" {
  value = openstack_networking_floatingip_v2.lb_fip.address
}

output "nfs_public_ip" {
  value = openstack_networking_floatingip_v2.nfs_fip.address
}

output "web_public_ips" {
  value = openstack_networking_floatingip_v2.web_fips[*].address
}

output "web_private_ips" {
  value = [
    for port in openstack_networking_port_v2.web_ports : port.all_fixed_ips[0]
  ]
}

output "lb_private_ip" {
  value = openstack_networking_port_v2.lb_port.all_fixed_ips[0]
}

output "nfs_private_ip" {
  value = openstack_networking_port_v2.nfs_port.all_fixed_ips[0]
}