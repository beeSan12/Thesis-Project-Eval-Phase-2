resource "openstack_networking_secgroup_v2" "web_sg" {
  name                 = var.security_group_name
  description          = "Security group for web servers"
  delete_default_rules = true
}

resource "openstack_networking_secgroup_rule_v2" "ssh_ingress" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
}

resource "openstack_networking_secgroup_rule_v2" "http_ingress" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 80
  port_range_max    = 80
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
}

resource "openstack_networking_secgroup_rule_v2" "egress_ipv4" {
  direction         = "egress"
  ethertype         = "IPv4"
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
}

resource "openstack_networking_secgroup_rule_v2" "egress_ipv6" {
  direction         = "egress"
  ethertype         = "IPv6"
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
}

resource "openstack_networking_network_v2" "private_net" {
  name = var.network_name
}

resource "openstack_networking_subnet_v2" "private_subnet" {
  name       = var.subnet_name
  network_id = openstack_networking_network_v2.private_net.id
  cidr       = "192.168.10.0/24"
  ip_version = 4
}

resource "openstack_compute_instance_v2" "webservers" {
  for_each    = var.servers
  name        = each.key
  image_name  = var.image_name
  flavor_name = var.flavor_name
  key_pair    = var.keypair_name

  security_groups = [
    openstack_networking_secgroup_v2.web_sg.name
  ]

  network {
    uuid = openstack_networking_network_v2.private_net.id
  }

  depends_on = [
    openstack_networking_subnet_v2.private_subnet
  ]

  metadata = {
    role         = "webserver"
    server_name  = each.key
    html_content = each.value.html_content
  }
}

resource "openstack_networking_router_v2" "router" {
  name                = var.router_name
  external_network_id = var.external_network_id
}

resource "openstack_networking_router_interface_v2" "router_interface_1" {
  router_id = openstack_networking_router_v2.router.id
  subnet_id = openstack_networking_subnet_v2.private_subnet.id
}

resource "openstack_networking_floatingip_v2" "webservers" {
  for_each = var.servers
  pool     = var.external_network_name
}

resource "openstack_compute_floatingip_associate_v2" "web_fip_association" {
  for_each    = var.servers
  floating_ip = openstack_networking_floatingip_v2.webservers[each.key].address
  instance_id = openstack_compute_instance_v2.webservers[each.key].id
}


resource "local_file" "ansible_inventory" {
  filename = "${path.module}/../ansible/inventory.ini"
  content = templatefile("${path.module}/templates/inventory.ini.tftpl", {
    ansible_user            = var.ansible_user
    ssh_private_key_file    = var.ssh_private_key_file
    servers = {
      for name, instance in openstack_compute_instance_v2.webservers :
      name => {
        ip           = instance.access_ip_v4 != "" ? instance.access_ip_v4 : instance.network[0].fixed_ip_v4
        html_content = var.servers[name].html_content
      }
    }
  })
}