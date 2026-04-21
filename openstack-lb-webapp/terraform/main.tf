resource "openstack_networking_network_v2" "network" {
  name           = var.private_network_name
  admin_state_up = true
}

resource "openstack_networking_subnet_v2" "subnet" {
  name       = var.subnet_name
  network_id = openstack_networking_network_v2.network.id
  cidr       = "192.168.199.0/24"
  ip_version = 4
}

resource "openstack_networking_router_v2" "router" {
  name                = var.router_name
  external_network_id = var.external_network_id
}

resource "openstack_networking_router_interface_v2" "router_interface" {
  router_id = openstack_networking_router_v2.router.id
  subnet_id = openstack_networking_subnet_v2.subnet.id
}

resource "openstack_networking_secgroup_v2" "web_sg" {
  name        = var.web_sg_name
  description = "Security group for web servers"
}

resource "openstack_networking_secgroup_rule_v2" "web_ssh_ingress" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = var.ssh_allowed_cidr
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
}

resource "openstack_networking_secgroup_rule_v2" "web_http_internal_ingress" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = var.web_http_port
  port_range_max    = var.web_http_port
  remote_ip_prefix  = var.private_subnet_cidr
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
}

resource "openstack_networking_secgroup_rule_v2" "web_egress_all" {
  direction         = "egress"
  ethertype         = "IPv4"
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
}

resource "openstack_networking_secgroup_rule_v2" "lb_egress_all" {
  direction         = "egress"
  ethertype         = "IPv4"
  security_group_id = openstack_networking_secgroup_v2.lb_sg.id
}


resource "openstack_networking_secgroup_v2" "lb_sg" {
  name        = var.lb_sg_name
  description = "Security group for load balancer"
}

resource "openstack_networking_secgroup_rule_v2" "lb_ssh_ingress" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.lb_sg.id
}

resource "openstack_networking_secgroup_rule_v2" "lb_http_ingress" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = var.lb_http_port
  port_range_max    = var.lb_http_port
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.lb_sg.id
}

resource "openstack_networking_port_v2" "port" {
  name               = var.port_name
  network_id         = openstack_networking_network_v2.network.id
  admin_state_up     = true
  security_group_ids = [openstack_networking_secgroup_v2.lb_sg.id]

  fixed_ip {
    subnet_id  = openstack_networking_subnet_v2.subnet.id
    ip_address = "192.168.199.10"
  }
}

resource "openstack_networking_port_v2" "web1_port" {
  name               = var.web1_port_name
  network_id         = openstack_networking_network_v2.network.id
  admin_state_up     = true
  security_group_ids = [openstack_networking_secgroup_v2.web_sg.id]
}

resource "openstack_networking_port_v2" "web2_port" {
  name               = var.web2_port_name
  network_id         = openstack_networking_network_v2.network.id
  admin_state_up     = true
  security_group_ids = [openstack_networking_secgroup_v2.web_sg.id]

}

resource "openstack_compute_instance_v2" "web1" {
  name            = var.instance_names.web1
  image_name      = var.image_name
  flavor_name     = var.flavor_name
  key_pair        = var.keypair_name
  security_groups = [openstack_networking_secgroup_v2.web_sg.name]

  network {
    port = openstack_networking_port_v2.web1_port.id
  }
}

resource "openstack_compute_instance_v2" "web2" {
  name            = var.instance_names.web2
  image_name      = var.image_name
  flavor_name     = var.flavor_name
  key_pair        = var.keypair_name
  security_groups = [openstack_networking_secgroup_v2.web_sg.name]

  network {
    port = openstack_networking_port_v2.web2_port.id
  }
}

resource "openstack_compute_instance_v2" "lb" {
  name            = var.instance_names.lb
  image_name      = var.image_name
  flavor_name     = var.flavor_name
  key_pair        = var.keypair_name
  security_groups = [openstack_networking_secgroup_v2.lb_sg.name]

  network {
    port = openstack_networking_port_v2.port.id
  }
}

resource "openstack_networking_floatingip_v2" "lb_fip" {
  pool = var.external_network_name
}

resource "openstack_compute_floatingip_associate_v2" "lb_fip_assoc" {
  floating_ip = openstack_networking_floatingip_v2.lb_fip.address
  instance_id = openstack_compute_instance_v2.lb.id
}

locals {
  web1_private_ip = openstack_compute_instance_v2.web1.network[0].fixed_ip_v4
  web2_private_ip = openstack_compute_instance_v2.web2.network[0].fixed_ip_v4
  lb_private_ip   = openstack_compute_instance_v2.lb.network[0].fixed_ip_v4
  lb_public_ip    = openstack_networking_floatingip_v2.lb_fip.address
}

resource "local_file" "ansible_inventory" {
  filename = "${path.module}/../ansible/inventory.ini"
  content  = <<-EOT
[webservers]
${var.instance_names.web1} ansible_host=${local.web1_private_ip} ansible_user=ubuntu
${var.instance_names.web2} ansible_host=${local.web2_private_ip} ansible_user=ubuntu

[loadbalancers]
${var.instance_names.lb} ansible_host=${local.lb_public_ip} ansible_user=ubuntu

[all:vars]
ansible_ssh_private_key_file=${var.ssh_private_key_path}
ansible_ssh_common_args='-o ProxyCommand="ssh -W %h:%p -i ${var.ssh_private_key_path} -o StrictHostKeyChecking=no ubuntu@${local.lb_public_ip}" -o StrictHostKeyChecking=no'
web1_private_ip=${local.web1_private_ip}
web2_private_ip=${local.web2_private_ip}
EOT
}

resource "local_file" "ansible_group_vars" {
  filename = "${path.module}/../ansible/group_vars/all.yml"
  content  = <<-EOT
web_http_port: ${var.web_http_port}
lb_http_port: ${var.lb_http_port}
upstream_servers:
  - { name: "${var.instance_names.web1}", ip: "${local.web1_private_ip}", port: ${var.web_http_port} }
  - { name: "${var.instance_names.web2}", ip: "${local.web2_private_ip}", port: ${var.web_http_port} }
EOT
}