terraform {
  required_version = ">= 1.3.0"

  required_providers {
    openstack = {
      source  = "terraform-provider-openstack/openstack"
      version = "~> 1.54"
    }
  }
}

# Provider configuration — credentials are sourced from environment variables
# (OS_AUTH_URL, OS_TENANT_NAME, OS_USERNAME, OS_PASSWORD, etc.)
provider "openstack" {
  region = var.region
}

# -------------------------------------------------------------------
# Security Group
# -------------------------------------------------------------------
resource "openstack_networking_secgroup_v2" "web_sg" {
  name                 = var.security_group_name
  description          = "Security group for web server: allows SSH and HTTP inbound"
  delete_default_rules = true
}

# Default egress — IPv4
resource "openstack_networking_secgroup_rule_v2" "egress_ipv4" {
  direction         = "egress"
  ethertype         = "IPv4"
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
}

# Default egress — IPv6
resource "openstack_networking_secgroup_rule_v2" "egress_ipv6" {
  direction         = "egress"
  ethertype         = "IPv6"
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
}

# Ingress — SSH (port 22)
resource "openstack_networking_secgroup_rule_v2" "ingress_ssh" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
}

# Ingress — HTTP (port 80)
resource "openstack_networking_secgroup_rule_v2" "ingress_http" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 80
  port_range_max    = 80
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
}

# -------------------------------------------------------------------
# Floating IP
# -------------------------------------------------------------------
resource "openstack_networking_floatingip_v2" "web_fip" {
  pool = var.floating_ip_pool
}

# -------------------------------------------------------------------
# Compute Instance
# -------------------------------------------------------------------
resource "openstack_networking_network_v2" "private_net" {
  name           = var.network_name
  admin_state_up = true
}

resource "openstack_networking_subnet_v2" "private_subnet" {
  name       = var.subnet_name
  network_id = openstack_networking_network_v2.private_net.id
  cidr       = "192.168.10.0/24"
  ip_version = 4
}

resource "openstack_networking_router_v2" "router" {
  name                = var.router_name
  external_network_id = var.external_network_id
}

resource "openstack_networking_router_interface_v2" "router_interface" {
  router_id = openstack_networking_router_v2.router.id
  subnet_id = openstack_networking_subnet_v2.private_subnet.id
}

resource "openstack_compute_instance_v2" "web_server" {
  name              = var.instance_name
  image_name        = var.image_name
  flavor_name       = var.flavor_name
  key_pair          = var.ssh_key_name
  availability_zone = var.availability_zone

  security_groups = [
    openstack_networking_secgroup_v2.web_sg.name
  ]

  network {
    uuid = openstack_networking_network_v2.private_net.id
  }
}

# -------------------------------------------------------------------
# Associate Floating IP with Instance
# -------------------------------------------------------------------
resource "openstack_compute_floatingip_associate_v2" "web_fip_assoc" {
  floating_ip = openstack_networking_floatingip_v2.web_fip.address
  instance_id = openstack_compute_instance_v2.web_server.id
}

# -------------------------------------------------------------------
# Generate Ansible Inventory
# -------------------------------------------------------------------
resource "local_file" "ansible_inventory" {
  content = templatefile("${path.module}/../ansible/inventory.tpl", {
    server_ip        = openstack_networking_floatingip_v2.web_fip.address
    ssh_user         = var.ssh_user
    private_key_path = var.private_key_path
  })
  filename = "${path.module}/../ansible/inventory.ini"

  depends_on = [openstack_compute_floatingip_associate_v2.web_fip_assoc]
}