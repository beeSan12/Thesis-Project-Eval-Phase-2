# ============================================================
# main.tf — Core infrastructure definition
#
# This file creates:
#   1. A security group with SSH and HTTP rules
#   2. Two compute instances (webserver1, webserver2)
#   3. Floating IPs so the servers are publicly reachable
#   4. A dynamic Ansible inventory file
#
# WHAT IS TERRAFORM DOING?
# Terraform reads this file, compares the desired state
# described here against the current state of your cloud,
# and makes only the necessary API calls to bring reality
# in line with the code. This is called "declarative" IaC —
# you say WHAT you want, not HOW to create it step-by-step.
# ============================================================

# -----------------------------------------------------------------
# Local Values
# -----------------------------------------------------------------
# Locals are like constants calculated once. They help you
# avoid repeating the same expression in multiple places
# (the DRY principle: Don't Repeat Yourself).
# -----------------------------------------------------------------

locals {
  # A common set of tags/metadata applied to every resource.
  # Consistent tagging is a governance best practice that helps
  # with cost tracking, ownership, and automated policy enforcement.
  common_tags = {
    environment = var.environment
    owner       = var.owner
    project     = var.project_name
    managed_by  = "terraform" # Signals to humans: don't edit manually!
  }

  # We define ingress rules as a map so we can iterate over them
  # with `for_each`. This is cleaner than copy-pasting resource
  # blocks for each port — and adding a new port means adding
  # just one map entry.
  ingress_rules = {
    ssh = {
      protocol         = "tcp"
      port_range_min   = 22
      port_range_max   = 22
      description      = "Allow SSH from trusted CIDRs"
      remote_ip_prefix = var.allowed_ssh_cidrs
    }
    http = {
      protocol         = "tcp"
      port_range_min   = 80
      port_range_max   = 80
      description      = "Allow HTTP"
      remote_ip_prefix = var.allowed_http_cidrs
    }
  }

  # Flatten the ingress rules so we get one rule per (protocol, CIDR) pair.
  # For example, if allowed_ssh_cidrs has 2 CIDRs, we create 2 SSH rules.
  # This is a common Terraform pattern when a resource accepts a single
  # value but you have a list of values to iterate over.
  ingress_rules_flat = flatten([
    for rule_key, rule in local.ingress_rules : [
      for idx, cidr in rule.remote_ip_prefix : {
        key              = "${rule_key}-${idx}"
        protocol         = rule.protocol
        port_range_min   = rule.port_range_min
        port_range_max   = rule.port_range_max
        description      = rule.description
        remote_ip_prefix = cidr
      }
    ]
  ])
}

resource "openstack_networking_network_v2" "network" {
  name           = var.network_name
  admin_state_up = "true"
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

resource "openstack_networking_port_v2" "port" {
  name               = var.port_name
  network_id         = openstack_networking_network_v2.network.id
  admin_state_up     = "true"
  security_group_ids = [openstack_networking_secgroup_v2.web_sg.id]

  fixed_ip {
    subnet_id  = openstack_networking_subnet_v2.subnet.id
    ip_address = "192.168.199.10"
  }
}

# =================================================================
# SECURITY GROUP
# =================================================================
# A security group acts like a virtual firewall around your
# instances. By default, OpenStack blocks all inbound traffic
# unless you explicitly allow it with rules.
#
# We set delete_default_rules = true so that Terraform manages
# ALL rules — the default egress rules OpenStack would create
# automatically are replaced by our explicitly defined ones.
# This gives us full visibility and control.
# =================================================================

resource "openstack_networking_secgroup_v2" "web_sg" {
  name                 = "${var.project_name}-${var.environment}-web-sg"
  description          = "Allow inbound SSH and HTTP for web servers"
  delete_default_rules = true

  # OpenStack doesn't support metadata/tags on security groups
  # in all deployments, but the name carries our naming convention.
}

# -----------------------------------------------------------------
# Egress Rules (outbound traffic)
# -----------------------------------------------------------------
# These allow your instances to reach the internet (e.g., to
# download packages with apt/yum). Without egress rules, your
# servers would be completely isolated.
# -----------------------------------------------------------------

resource "openstack_networking_secgroup_rule_v2" "egress_v4" {
  direction         = "egress"
  ethertype         = "IPv4"
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
  description       = "Allow all outbound IPv4 traffic"
}

resource "openstack_networking_secgroup_rule_v2" "egress_v6" {
  direction         = "egress"
  ethertype         = "IPv6"
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
  description       = "Allow all outbound IPv6 traffic"
}

# -----------------------------------------------------------------
# Ingress Rules (inbound traffic)
# -----------------------------------------------------------------
# We iterate over our flattened rules map. Each entry creates
# one security group rule resource. `for_each` requires a map
# with string keys, so we convert our list to a map using the
# composite key we built earlier.
# -----------------------------------------------------------------

resource "openstack_networking_secgroup_rule_v2" "ingress" {
  for_each = { for rule in local.ingress_rules_flat : rule.key => rule }

  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = each.value.protocol
  port_range_min    = each.value.port_range_min
  port_range_max    = each.value.port_range_max
  remote_ip_prefix  = each.value.remote_ip_prefix
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
  description       = each.value.description
}

# =================================================================
# FLOATING IPs
# =================================================================
# In OpenStack, instances get private IPs by default. A "floating
# IP" is a public IP address that you attach to an instance so
# it can be reached from outside the private network — similar
# to an Elastic IP in AWS.
# =================================================================

resource "openstack_networking_floatingip_v2" "fip" {
  for_each = var.webservers

  pool        = var.floating_ip_pool
  description = "Floating IP for ${each.value.name}"
}

# =================================================================
# COMPUTE INSTANCES
# =================================================================
# Each entry in var.webservers creates one virtual machine.
# `for_each` iterates over the map, and `each.key` / `each.value`
# give us the current key ("webserver1") and value ({name = "webserver1"}).
#
# WHY for_each INSTEAD OF count?
# - count uses numeric indices (0, 1, 2). If you remove the first
#   item, Terraform wants to destroy and recreate everything after it.
# - for_each uses string keys. Removing "webserver1" only affects
#   that one instance — much safer.
# =================================================================

resource "openstack_compute_instance_v2" "webserver" {
  for_each = var.webservers

  name            = "${var.project_name}-${var.environment}-${each.value.name}"
  image_id        = var.image_id
  flavor_name     = var.flavor_name
  key_pair        = var.keypair_name
  security_groups = [openstack_networking_secgroup_v2.web_sg.name]

  # Attach the instance to the specified network.
  network {
    uuid = openstack_networking_network_v2.network.id
  }

  # Metadata (tags) for governance, cost tracking, and automation.
  metadata = merge(local.common_tags, {
    role        = "webserver"
    server_name = each.value.name
  })

  # lifecycle block prevents accidental destruction of instances
  # during a `terraform apply`. You must explicitly run
  # `terraform destroy` or remove the block to tear down.
  # Uncomment for production use:
  # lifecycle {
  #   prevent_destroy = true
  # }
}

# =================================================================
# FLOATING IP ASSOCIATIONS
# =================================================================
# This links each floating IP to its corresponding instance.
# The association is a separate resource so that Terraform can
# manage the lifecycle of the IP and the instance independently.
# =================================================================

resource "openstack_compute_floatingip_associate_v2" "fip_assoc" {
  for_each = var.webservers

  floating_ip = openstack_networking_floatingip_v2.fip[each.key].address
  instance_id = openstack_compute_instance_v2.webserver[each.key].id
}

# =================================================================
# DYNAMIC ANSIBLE INVENTORY
# =================================================================
# Instead of manually maintaining an inventory file, we let
# Terraform generate one automatically. This guarantees the
# inventory always matches the actual infrastructure.
#
# The `templatefile` function renders a template (like Jinja2
# in Python) with the variables we pass. The result is written
# to a local file that Ansible can consume.
# =================================================================

resource "local_file" "ansible_inventory" {
  filename        = "${path.module}/../ansible/inventory.ini"
  file_permission = "0640" # Owner read/write, group read, no public access

  content = templatefile("${path.module}/templates/inventory.tpl", {
    webservers = {
      for key, ws in var.webservers : key => {
        ansible_host = openstack_networking_floatingip_v2.fip[key].address
        hostname     = ws.name
      }
    }
    ssh_user = var.ssh_user
  })

  # This dependency ensures the inventory is generated only after
  # floating IPs are associated, so the file contains valid IPs.
  depends_on = [
    openstack_compute_floatingip_associate_v2.fip_assoc
  ]
}