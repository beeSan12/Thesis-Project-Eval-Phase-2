###############################################
# Security group for the web server instance  #
###############################################

resource "openstack_networking_secgroup_v2" "web" {
  # A security group acts like a virtual firewall around the instance.
  name                 = "${var.instance_name}-sg"
  description          = "Security group for single web server"
  delete_default_rules = true
}

# Explicit egress rule for IPv4.
# We define egress rules ourselves so Terraform fully manages the rule set.
resource "openstack_networking_secgroup_rule_v2" "egress_ipv4" {
  direction         = "egress"
  ethertype         = "IPv4"
  security_group_id = openstack_networking_secgroup_v2.web.id
}

# Explicit egress rule for IPv6.
resource "openstack_networking_secgroup_rule_v2" "egress_ipv6" {
  direction         = "egress"
  ethertype         = "IPv6"
  security_group_id = openstack_networking_secgroup_v2.web.id
}

# Allow inbound SSH so Ansible and administrators can connect.
# Best practice: restrict this to a trusted CIDR, not the whole internet.
resource "openstack_networking_secgroup_rule_v2" "ssh_ingress" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = var.http_allowed_cidr
  security_group_id = openstack_networking_secgroup_v2.web.id
  description       = "Allow SSH from trusted network"
}

# Allow inbound HTTP so users can reach the nginx web server.
resource "openstack_networking_secgroup_rule_v2" "http_ingress" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 80
  port_range_max    = 80
  remote_ip_prefix  = var.http_allowed_cidr
  security_group_id = openstack_networking_secgroup_v2.web.id
  description       = "Allow HTTP"
}

########################
# Compute instance     #
########################

resource "openstack_networking_network_v2" "network" {
  name = var.network_name
}

resource "openstack_networking_subnet_v2" "subnet" {
  name       = var.subnet_name
  network_id = openstack_networking_network_v2.network.id
  cidr       = "192.168.10.0/24"
  ip_version = 4
}

resource "openstack_networking_router_v2" "router" {
  name                = var.router_name
  admin_state_up      = true
  external_network_id = var.external_network_id
}

resource "openstack_networking_router_interface_v2" "router_interface" {
  router_id = openstack_networking_router_v2.router.id
  subnet_id = openstack_networking_subnet_v2.subnet.id
}

resource "openstack_compute_instance_v2" "web" {
  # This creates one VM instance.
  name            = var.instance_name
  image_name      = var.image_name
  flavor_name     = var.flavor_name
  key_pair        = var.ssh_key_name
  security_groups = [openstack_networking_secgroup_v2.web.name]

  # Attach the instance to the chosen network.
  network {
    uuid        = openstack_networking_network_v2.network.id
    fixed_ip_v4 = var.instance_fixed_ip_v4
  }
}

########################
# Floating IP          #
########################

# A floating IP provides public connectivity to the instance.
resource "openstack_networking_floatingip_v2" "web" {
  pool = var.floating_network_name
}

# Associate the public floating IP to the VM.
resource "openstack_compute_floatingip_associate_v2" "web" {
  floating_ip = openstack_networking_floatingip_v2.web.address
  instance_id = openstack_compute_instance_v2.web.id
}

##############################################
# Local files used by the Ansible workflow   #
##############################################

# Generate a simple inventory file for Ansible.
# This lets us avoid manually typing the server IP after Terraform completes.
resource "local_file" "ansible_inventory" {
  filename = "${path.module}/inventory.ini"
  content  = <<-EOT
    [web]
    ${openstack_networking_floatingip_v2.web.address} ansible_user=${var.ssh_user} ansible_ssh_private_key_file=${var.private_key_path}
  EOT
}

# Generate the HTML file locally so Ansible can copy it to the server.
resource "local_file" "web_content" {
  filename = "${path.module}/generated-index.html"
  content  = var.web_content
}