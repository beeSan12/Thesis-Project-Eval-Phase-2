terraform {
  required_version = ">= 1.3.0"

  required_providers {
    openstack = {
      source  = "terraform-provider-openstack/openstack"
      version = "~> 1.54"
    }
  }
}

provider "openstack" {
  auth_url    = var.openstack_auth_url
  region      = var.openstack_region
  tenant_name = var.openstack_tenant_name
  user_name   = var.openstack_user_name
  password    = var.openstack_password
}

# -------------------------------------------------------------------
# Data Sources
# -------------------------------------------------------------------

data "openstack_networking_network_v2" "external" {
  name = var.external_network_name
}

data "openstack_images_image_v2" "os_image" {
  name        = var.image_name
  most_recent = true
}

data "openstack_compute_flavor_v2" "instance_flavor" {
  name = var.flavor_name
}

# -------------------------------------------------------------------
# Network
# -------------------------------------------------------------------

resource "openstack_networking_network_v2" "internal" {
  name           = "lb-internal-net"
  admin_state_up = true
}

resource "openstack_networking_subnet_v2" "internal" {
  name            = "lb-internal-subnet"
  network_id      = openstack_networking_network_v2.internal.id
  cidr            = var.internal_network_cidr
  ip_version      = 4
  dns_nameservers = var.dns_nameservers
}

resource "openstack_networking_router_v2" "router" {
  name                = "lb-router"
  admin_state_up      = true
  external_network_id = data.openstack_networking_network_v2.external.id
}

resource "openstack_networking_router_interface_v2" "router_iface" {
  router_id = openstack_networking_router_v2.router.id
  subnet_id = openstack_networking_subnet_v2.internal.id
}

# -------------------------------------------------------------------
# Security Groups
# -------------------------------------------------------------------

# --- Web Server Security Group ---

resource "openstack_networking_secgroup_v2" "webserver_sg" {
  name                 = "webserver-sg"
  description          = "Security group for web servers"
  delete_default_rules = true
}

# Allow inbound SSH from anywhere
resource "openstack_networking_secgroup_rule_v2" "ws_ssh_ingress" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.webserver_sg.id
}

# Allow inbound HTTP ONLY from internal network
resource "openstack_networking_secgroup_rule_v2" "ws_http_ingress_internal" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = var.webserver_port
  port_range_max    = var.webserver_port
  remote_ip_prefix  = var.internal_network_cidr
  security_group_id = openstack_networking_secgroup_v2.webserver_sg.id
}

# Egress IPv4 (all)
resource "openstack_networking_secgroup_rule_v2" "ws_egress_v4" {
  direction         = "egress"
  ethertype         = "IPv4"
  security_group_id = openstack_networking_secgroup_v2.webserver_sg.id
}

# Egress IPv6 (all)
resource "openstack_networking_secgroup_rule_v2" "ws_egress_v6" {
  direction         = "egress"
  ethertype         = "IPv6"
  security_group_id = openstack_networking_secgroup_v2.webserver_sg.id
}

# --- Load Balancer Security Group ---

resource "openstack_networking_secgroup_v2" "lb_sg" {
  name                 = "loadbalancer-sg"
  description          = "Security group for load balancer"
  delete_default_rules = true
}

# Allow inbound SSH from anywhere
resource "openstack_networking_secgroup_rule_v2" "lb_ssh_ingress" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.lb_sg.id
}

# Allow inbound HTTP on lb_port from external network (0.0.0.0/0)
resource "openstack_networking_secgroup_rule_v2" "lb_http_ingress" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = var.lb_port
  port_range_max    = var.lb_port
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.lb_sg.id
}

# NOTE: No rule for port 80 on the LB — it is intentionally NOT exposed.

# Egress IPv4 (all)
resource "openstack_networking_secgroup_rule_v2" "lb_egress_v4" {
  direction         = "egress"
  ethertype         = "IPv4"
  security_group_id = openstack_networking_secgroup_v2.lb_sg.id
}

# Egress IPv6 (all)
resource "openstack_networking_secgroup_rule_v2" "lb_egress_v6" {
  direction         = "egress"
  ethertype         = "IPv6"
  security_group_id = openstack_networking_secgroup_v2.lb_sg.id
}

# -------------------------------------------------------------------
# Compute Instances — Web Servers
# -------------------------------------------------------------------

resource "openstack_compute_instance_v2" "webserver1" {
  name            = "webserver1"
  image_id        = data.openstack_images_image_v2.os_image.id
  flavor_id       = data.openstack_compute_flavor_v2.instance_flavor.id
  key_pair        = var.keypair_name
  security_groups = [openstack_networking_secgroup_v2.webserver_sg.name]

  network {
    uuid = openstack_networking_network_v2.internal.id
  }

  depends_on = [openstack_networking_router_interface_v2.router_iface]
}

resource "openstack_compute_instance_v2" "webserver2" {
  name            = "webserver2"
  image_id        = data.openstack_images_image_v2.os_image.id
  flavor_id       = data.openstack_compute_flavor_v2.instance_flavor.id
  key_pair        = var.keypair_name
  security_groups = [openstack_networking_secgroup_v2.webserver_sg.name]

  network {
    uuid = openstack_networking_network_v2.internal.id
  }

  depends_on = [openstack_networking_router_interface_v2.router_iface]
}

# -------------------------------------------------------------------
# Compute Instance — Load Balancer
# -------------------------------------------------------------------

resource "openstack_compute_instance_v2" "loadbalancer" {
  name            = "loadbalancer"
  image_id        = data.openstack_images_image_v2.os_image.id
  flavor_id       = data.openstack_compute_flavor_v2.instance_flavor.id
  key_pair        = var.keypair_name
  security_groups = [openstack_networking_secgroup_v2.lb_sg.name]

  network {
    uuid = openstack_networking_network_v2.internal.id
  }

  depends_on = [openstack_networking_router_interface_v2.router_iface]
}

# -------------------------------------------------------------------
# Floating IPs (for SSH access and LB external access)
# -------------------------------------------------------------------

resource "openstack_networking_floatingip_v2" "webserver1_fip" {
  pool = var.external_network_name
}

resource "openstack_networking_floatingip_v2" "webserver2_fip" {
  pool = var.external_network_name
}

resource "openstack_networking_floatingip_v2" "lb_fip" {
  pool = var.external_network_name
}

resource "openstack_compute_floatingip_associate_v2" "webserver1_fip_assoc" {
  floating_ip = openstack_networking_floatingip_v2.webserver1_fip.address
  instance_id = openstack_compute_instance_v2.webserver1.id
}

resource "openstack_compute_floatingip_associate_v2" "webserver2_fip_assoc" {
  floating_ip = openstack_networking_floatingip_v2.webserver2_fip.address
  instance_id = openstack_compute_instance_v2.webserver2.id
}

resource "openstack_compute_floatingip_associate_v2" "lb_fip_assoc" {
  floating_ip = openstack_networking_floatingip_v2.lb_fip.address
  instance_id = openstack_compute_instance_v2.loadbalancer.id
}