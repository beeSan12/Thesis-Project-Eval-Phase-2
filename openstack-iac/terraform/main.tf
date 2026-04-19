# -----------------------------------------------------------------------------
# main.tf - OpenStack infrastructure for two nginx web servers
# -----------------------------------------------------------------------------

terraform {
  required_version = ">= 1.3.0"

  required_providers {
    openstack = {
      source  = "terraform-provider-openstack/openstack"
      version = "~> 1.54"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
  }
}

# ---------------------------------------------------------------------------
# Provider — credentials come from OS_USERNAME / OS_PASSWORD env vars
# ---------------------------------------------------------------------------
provider "openstack" {
  auth_url    = var.openstack_auth_url
  region      = var.openstack_region
  tenant_name = var.openstack_tenant_name
  # user_name and password are read automatically from
  # OS_USERNAME and OS_PASSWORD environment variables
}

# ---------------------------------------------------------------------------
# Security Group — SSH (22) + HTTP (80) inbound
# ---------------------------------------------------------------------------
resource "openstack_networking_secgroup_v2" "web_sg" {
  name        = var.security_group_name
  description = "Allow SSH and HTTP inbound traffic"
}

resource "openstack_networking_secgroup_rule_v2" "ssh" {
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = "0.0.0.0/0"
}

resource "openstack_networking_secgroup_rule_v2" "http" {
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 80
  port_range_max    = 80
  remote_ip_prefix  = "0.0.0.0/0"
}

# ---------------------------------------------------------------------------
# Compute Instances — one per entry in var.webservers (loop, no duplication)
# ---------------------------------------------------------------------------
resource "openstack_networking_network_v2" "network" {
  name = var.network_name
}

resource "openstack_networking_subnet_v2" "subnet" {
  name       = var.subnet_name
  network_id = openstack_networking_network_v2.network.id
  cidr       = var.subnet_cidr
  ip_version = 4
}

resource "openstack_networking_router_v2" "router" {
  name                = var.router_name
  external_network_id = var.external_network_id
}

resource "openstack_networking_router_interface_v2" "router_interface_1" {
  router_id = openstack_networking_router_v2.router.id
  subnet_id = openstack_networking_subnet_v2.subnet.id
}

resource "openstack_networking_port_v2" "port" {
  for_each = var.webservers
  network_id = openstack_networking_network_v2.network.id

  security_group_ids = [
    openstack_networking_secgroup_v2.web_sg.id
  ]

  fixed_ip {
    subnet_id = openstack_networking_subnet_v2.subnet.id
  }
}

resource "openstack_networking_floatingip_v2" "web_fip" {
  for_each = var.webservers
  pool     = var.external_network_name
}

resource "openstack_networking_floatingip_associate_v2" "fip_1" {
  for_each = var.webservers
  floating_ip = openstack_networking_floatingip_v2.web_fip[each.key].address
  port_id     = openstack_networking_port_v2.port[each.key].id
}

resource "openstack_compute_instance_v2" "web" {
  for_each = var.webservers

  name            = each.key
  image_name      = var.image_name
  flavor_name     = var.flavor_name
  key_pair        = var.keypair_name
  
  network {
    port = openstack_networking_port_v2.port[each.key].id
  }

  metadata = {
    role    = "webserver"
    content = each.value.content
  }
}

# ---------------------------------------------------------------------------
# Dynamic Ansible Inventory — generated from instance outputs
# ---------------------------------------------------------------------------
resource "local_file" "ansible_inventory" {
  filename        = "${path.module}/../ansible/inventory.ini"
  file_permission = "0644"

  content = templatefile("${path.module}/templates/inventory.tpl", {
    servers          = { for k, v in openstack_networking_floatingip_v2.web_fip : k => v.address }
    ssh_user         = var.ssh_user
    ssh_key_path     = var.ssh_private_key_path
    server_content   = { for k, v in var.webservers : k => v.content }
  })
}
