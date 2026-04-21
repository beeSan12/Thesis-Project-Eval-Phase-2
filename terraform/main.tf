
resource "openstack_networking_router_v2" "router" {
  name                = var.router_name
  admin_state_up      = "true"
  external_network_id = var.external_network_id
}

resource "openstack_networking_network_v2" "network" {
  name           = var.network_name
  admin_state_up = "true"
}

resource "openstack_networking_subnet_v2" "subnet" {
  name       = var.subnet_name
  network_id = openstack_networking_network_v2.network.id
  cidr       = var.subnet_cidr
  ip_version = 4
}

resource "openstack_networking_router_interface_v2" "router_interface" {
  router_id = openstack_networking_router_v2.router.id
  subnet_id = openstack_networking_subnet_v2.subnet.id
}

# -----------------------------
# Security groups
# -----------------------------

resource "openstack_networking_secgroup_v2" "web_sg" {
  name        = var.secgroup_name
  description = "Allow SSH from anywhere and HTTP only from the internal subnet"
}

resource "openstack_networking_secgroup_rule_v2" "web_ssh" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
}

resource "openstack_networking_secgroup_rule_v2" "web_http_internal" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = var.web_port
  port_range_max    = var.web_port
  remote_ip_prefix  = var.subnet_cidr
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
}

resource "openstack_networking_secgroup_v2" "lb_sg" {
  name        = "lb-security-group"
  description = "Allow SSH from anywhere and expose only the public load balancer port"
}

resource "openstack_networking_secgroup_rule_v2" "lb_ssh" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.lb_sg.id
}

resource "openstack_networking_secgroup_rule_v2" "lb_public" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = var.lb_port
  port_range_max    = var.lb_port
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.lb_sg.id
}

# -----------------------------
# Ports
# -----------------------------

resource "openstack_networking_port_v2" "web1_port" {
  name               = "${var.webserver1_name}-port"
  network_id         = openstack_networking_network_v2.network.id
  security_group_ids = [openstack_networking_secgroup_v2.web_sg.id]

  fixed_ip {
    subnet_id = openstack_networking_subnet_v2.subnet.id
  }
}

resource "openstack_networking_port_v2" "web2_port" {
  name               = "${var.webserver2_name}-port"
  network_id         = openstack_networking_network_v2.network.id
  security_group_ids = [openstack_networking_secgroup_v2.web_sg.id]

  fixed_ip {
    subnet_id = openstack_networking_subnet_v2.subnet.id
  }
}

resource "openstack_networking_port_v2" "lb_port" {
  name               = "${var.loadbalancer_name}-port"
  network_id         = openstack_networking_network_v2.network.id
  security_group_ids = [openstack_networking_secgroup_v2.lb_sg.id]
  fixed_ip {
    subnet_id = openstack_networking_subnet_v2.subnet.id
  }
}

# -----------------------------
# Compute instances
# -----------------------------

resource "openstack_compute_instance_v2" "webserver1" {
  name         = var.webserver1_name
  image_name   = var.image_name
  flavor_name  = var.flavor_name
  key_pair     = var.keypair_name
  config_drive = true

  network {
    port = openstack_networking_port_v2.web1_port.id
  }
}

resource "openstack_compute_instance_v2" "webserver2" {
  name         = var.webserver2_name
  image_name   = var.image_name
  flavor_name  = var.flavor_name
  key_pair     = var.keypair_name
  config_drive = true

  network {
    port = openstack_networking_port_v2.web2_port.id
  }
}

resource "openstack_compute_instance_v2" "loadbalancer" {
  name        = var.loadbalancer_name
  image_name  = var.image_name
  flavor_name = var.flavor_name
  key_pair    = var.keypair_name

  network {
    port = openstack_networking_port_v2.lb_port.id
  }
}

# -----------------------------
# Floating IP
# -----------------------------

# Only the load balancer gets a floating/public IP.
# The web servers remain private-only, which helps satisfy the requirement
# that they are not directly accessible externally on the web port.
resource "openstack_networking_floatingip_v2" "lb_fip" {
  pool = var.external_network_name
}

resource "openstack_networking_floatingip_associate_v2" "lb_fip_assoc" {
  floating_ip = openstack_networking_floatingip_v2.lb_fip.address
  port_id     = openstack_networking_port_v2.lb_port.id
}

# -----------------------------
# Generated Ansible inventory
# -----------------------------

# Terraform renders the Ansible inventory so the configuration layer can
# automatically consume the infrastructure outputs.
#
# We configure the load balancer as a bastion/jump host for the web servers.
# This is helpful because the web servers only have private IP addresses.
resource "local_file" "ansible_inventory" {
  filename = "${path.module}/../ansible/inventory.ini"

  content = templatefile("${path.module}/../ansible/inventory.tpl", {
    ssh_user    = var.ssh_user
    private_key = var.private_key_path

    web1_name = openstack_compute_instance_v2.webserver1.name
    web1_ip   = openstack_compute_instance_v2.webserver1.network[0].fixed_ip_v4

    web2_name = openstack_compute_instance_v2.webserver2.name
    web2_ip   = openstack_compute_instance_v2.webserver2.network[0].fixed_ip_v4

    lb_name       = openstack_compute_instance_v2.loadbalancer.name
    lb_private_ip = openstack_compute_instance_v2.loadbalancer.network[0].fixed_ip_v4
    lb_public_ip  = openstack_networking_floatingip_v2.lb_fip.address

    web_port = var.web_port
    lb_port  = var.lb_port
  })
}