provider "openstack" {
  # Credentials should ideally come from environment variables or a secure
  # secret source. Terraform variables are supported here, but avoid storing
  # secret values in version control.
  auth_url    = var.openstack_auth_url
  region      = var.openstack_region
  tenant_name = var.openstack_tenant_name
  user_name   = var.openstack_user_name
  password    = var.openstack_password
}

# Look up the existing private network by name.
data "openstack_networking_network_v2" "private_network" {
  name = var.network_name
}

# -----------------------------
# Security groups
# -----------------------------

resource "openstack_compute_secgroup_v2" "web_sg" {
  name        = "web-security-group"
  description = "Allow SSH from anywhere and HTTP only from the internal subnet"

  # SSH is open so administrators (or the bastion-assisted Ansible run) can manage the host.
  rule {
    from_port   = 22
    to_port     = 22
    ip_protocol = "tcp"
    cidr        = "0.0.0.0/0"
  }

  # IMPORTANT:
  # Backend web servers should NOT be directly reachable from external networks.
  # This rule only permits the internal subnet to access the web service.
  rule {
    from_port   = var.web_port
    to_port     = var.web_port
    ip_protocol = "tcp"
    cidr        = var.subnet_cidr
  }
}

resource "openstack_compute_secgroup_v2" "lb_sg" {
  name        = "lb-security-group"
  description = "Allow SSH from anywhere and expose only the public load balancer port"

  rule {
    from_port   = 22
    to_port     = 22
    ip_protocol = "tcp"
    cidr        = "0.0.0.0/0"
  }

  # The load balancer listens publicly on 8082 (or whatever lb_port is set to).
  # We intentionally do NOT open port 80 here.
  rule {
    from_port   = var.lb_port
    to_port     = var.lb_port
    ip_protocol = "tcp"
    cidr        = "0.0.0.0/0"
  }
}

# -----------------------------
# Compute instances
# -----------------------------

resource "openstack_compute_instance_v2" "webserver1" {
  name            = var.webserver1_name
  image_name      = var.image_name
  flavor_name     = var.flavor_name
  key_pair        = var.keypair_name
  security_groups = [openstack_compute_secgroup_v2.web_sg.name]

  network {
    uuid = data.openstack_networking_network_v2.private_network.id
  }
}

resource "openstack_compute_instance_v2" "webserver2" {
  name            = var.webserver2_name
  image_name      = var.image_name
  flavor_name     = var.flavor_name
  key_pair        = var.keypair_name
  security_groups = [openstack_compute_secgroup_v2.web_sg.name]

  network {
    uuid = data.openstack_networking_network_v2.private_network.id
  }
}

resource "openstack_compute_instance_v2" "loadbalancer" {
  name            = var.loadbalancer_name
  image_name      = var.image_name
  flavor_name     = var.flavor_name
  key_pair        = var.keypair_name
  security_groups = [openstack_compute_secgroup_v2.lb_sg.name]

  network {
    uuid = data.openstack_networking_network_v2.private_network.id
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

resource "openstack_compute_floatingip_associate_v2" "lb_fip_assoc" {
  floating_ip = openstack_networking_floatingip_v2.lb_fip.address
  instance_id = openstack_compute_instance_v2.loadbalancer.id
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
    ssh_user      = var.ssh_user
    private_key   = var.private_key_path

    web1_name     = openstack_compute_instance_v2.webserver1.name
    web1_ip       = openstack_compute_instance_v2.webserver1.network[0].fixed_ip_v4

    web2_name     = openstack_compute_instance_v2.webserver2.name
    web2_ip       = openstack_compute_instance_v2.webserver2.network[0].fixed_ip_v4

    lb_name       = openstack_compute_instance_v2.loadbalancer.name
    lb_private_ip = openstack_compute_instance_v2.loadbalancer.network[0].fixed_ip_v4
    lb_public_ip  = openstack_networking_floatingip_v2.lb_fip.address

    web_port      = var.web_port
    lb_port       = var.lb_port
  })
}