###############################################
# Security group for the web server instance  #
###############################################

"openstack_networking_secgroup_v2"">resource "openstack_networking_secgroup_v2" "web" {
  # A security group acts like a virtual firewall around the instance.
  name                 = "${var.instance_name}-sg"
  description          = "Security group for single web server"
  delete_default_rules = true
}

# Explicit egress rule for IPv4.
# We define egress rules ourselves so Terraform fully manages the rule set.
"openstack_networking_secgroup_rule_v2"">resource "openstack_networking_secgroup_rule_v2" "egress_ipv4" {
  direction         = "egress"
  ethertype         = "IPv4"
  security_group_id = openstack_networking_secgroup_v2.web.id
}

# Explicit egress rule for IPv6.
"openstack_networking_secgroup_rule_v2"">resource "openstack_networking_secgroup_rule_v2" "egress_ipv6" {
  direction         = "egress"
  ethertype         = "IPv6"
  security_group_id = openstack_networking_secgroup_v2.web.id
}

# Allow inbound SSH so Ansible and administrators can connect.
# Best practice: restrict this to a trusted CIDR, not the whole internet.
"openstack_networking_secgroup_rule_v2"">resource "openstack_networking_secgroup_rule_v2" "ssh_ingress" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = var.ssh_allowed_cidr
  security_group_id = openstack_networking_secgroup_v2.web.id
  description       = "Allow SSH from trusted network"
}

# Allow inbound HTTP so users can reach the nginx web server.
"openstack_networking_secgroup_rule_v2"">resource "openstack_networking_secgroup_rule_v2" "http_ingress" {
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

"openstack_compute_instance_v2"">resource "openstack_compute_instance_v2" "web" {
  # This creates one VM instance.
  name            = var.instance_name
  image_name      = var.image_name
  flavor_name     = var.flavor_name
  key_pair        = var.ssh_key_name
  security_groups = [openstack_networking_secgroup_v2.web.name]

  # Attach the instance to the chosen network.
  network {
    name        = var.network_name
    fixed_ip_v4 = var.instance_fixed_ip_v4
  }
}

########################
# Floating IP          #
########################

# A floating IP provides public connectivity to the instance.
"openstack_networking_floatingip_v2"">resource "openstack_networking_floatingip_v2" "web" {
  pool = var.floating_network_name
}

# Associate the public floating IP to the VM.
"openstack_compute_floatingip_associate_v2"">resource "openstack_compute_floatingip_associate_v2" "web" {
  floating_ip = openstack_networking_floatingip_v2.web.address
  instance_id = openstack_compute_instance_v2.web.id
}

##############################################
# Local files used by the Ansible workflow   #
##############################################

# Generate a simple inventory file for Ansible.
# This lets us avoid manually typing the server IP after Terraform completes.
"local_file"">resource "local_file" "ansible_inventory" {
  filename = "${path.module}/inventory.ini"
  content  = <<-EOT
    [web]
    ${openstack_networking_floatingip_v2.web.address} ansible_user=${var.ssh_user} ansible_ssh_private_key_file=${var.private_key_path}
  EOT
}

# Generate the HTML file locally so Ansible can copy it to the server.
"local_file"">resource "local_file" "web_content" {
  filename = "${path.module}/generated-index.html"
  content  = var.web_content
}