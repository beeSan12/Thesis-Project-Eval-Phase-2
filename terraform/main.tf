provider "openstack" {}

data "openstack_networking_network_v2" "external" {
  name = var.external_network_name
}

resource "openstack_networking_network_v2" "network_1" {
  name           = var.internal_network_name
  admin_state_up = "true"
}

resource "openstack_networking_subnet_v2" "subnet_1" {
  name       = var.subnet_name
  network_id = openstack_networking_network_v2.network_1.id
  cidr       = var.internal_subnet_cidr
  ip_version = 4
}

resource "openstack_networking_router_v2" "router_1" {
  name                = "${var.instance_name_prefix}-router"
  external_network_id = data.openstack_networking_network_v2.external.id
}

resource "openstack_networking_router_interface_v2" "router_interface_1" {
  router_id = openstack_networking_router_v2.router_1.id
  subnet_id = openstack_networking_subnet_v2.subnet_1.id
}

# -------------------------
# Security Groups
# -------------------------

resource "openstack_networking_secgroup_v2" "web_sg" {
  name                 = "${var.instance_name_prefix}-web-sg"
  description          = "Security group for web servers"
  delete_default_rules = true
}

resource "openstack_networking_secgroup_rule_v2" "web_egress_v4" {
  direction         = "egress"
  ethertype         = "IPv4"
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
}

resource "openstack_networking_secgroup_rule_v2" "web_egress_v6" {
  direction         = "egress"
  ethertype         = "IPv6"
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
}

resource "openstack_networking_secgroup_rule_v2" "web_ssh" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = var.ssh_allowed_cidr
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
}

resource "openstack_networking_secgroup_rule_v2" "web_http_internal" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 80
  port_range_max    = 80
  remote_ip_prefix  = var.internal_subnet_cidr
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
}

resource "openstack_networking_secgroup_v2" "lb_sg" {
  name                 = "${var.instance_name_prefix}-lb-sg"
  description          = "Security group for load balancer"
  delete_default_rules = true
}

resource "openstack_networking_secgroup_rule_v2" "lb_egress_v4" {
  direction         = "egress"
  ethertype         = "IPv4"
  security_group_id = openstack_networking_secgroup_v2.lb_sg.id
}

resource "openstack_networking_secgroup_rule_v2" "lb_egress_v6" {
  direction         = "egress"
  ethertype         = "IPv6"
  security_group_id = openstack_networking_secgroup_v2.lb_sg.id
}

resource "openstack_networking_secgroup_rule_v2" "lb_ssh" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = var.ssh_allowed_cidr
  security_group_id = openstack_networking_secgroup_v2.lb_sg.id
}

resource "openstack_networking_secgroup_rule_v2" "lb_http_8082" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 8082
  port_range_max    = 8082
  remote_ip_prefix  = var.external_http_cidr
  security_group_id = openstack_networking_secgroup_v2.lb_sg.id
}

resource "openstack_networking_secgroup_v2" "nfs_sg" {
  name                 = "${var.instance_name_prefix}-nfs-sg"
  description          = "Security group for NFS server"
  delete_default_rules = true
}

resource "openstack_networking_secgroup_rule_v2" "nfs_egress_v4" {
  direction         = "egress"
  ethertype         = "IPv4"
  security_group_id = openstack_networking_secgroup_v2.nfs_sg.id
}

resource "openstack_networking_secgroup_rule_v2" "nfs_egress_v6" {
  direction         = "egress"
  ethertype         = "IPv6"
  security_group_id = openstack_networking_secgroup_v2.nfs_sg.id
}

resource "openstack_networking_secgroup_rule_v2" "nfs_ssh" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = var.ssh_allowed_cidr
  security_group_id = openstack_networking_secgroup_v2.nfs_sg.id
}

# NFS traffic from web servers only
resource "openstack_networking_secgroup_rule_v2" "nfs_tcp_2049" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 2049
  port_range_max    = 2049
  remote_group_id   = openstack_networking_secgroup_v2.web_sg.id
  security_group_id = openstack_networking_secgroup_v2.nfs_sg.id
}

resource "openstack_networking_secgroup_rule_v2" "nfs_udp_2049" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "udp"
  port_range_min    = 2049
  port_range_max    = 2049
  remote_group_id   = openstack_networking_secgroup_v2.web_sg.id
  security_group_id = openstack_networking_secgroup_v2.nfs_sg.id
}

resource "openstack_networking_secgroup_rule_v2" "nfs_tcp_111" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 111
  port_range_max    = 111
  remote_group_id   = openstack_networking_secgroup_v2.web_sg.id
  security_group_id = openstack_networking_secgroup_v2.nfs_sg.id
}

resource "openstack_networking_secgroup_rule_v2" "nfs_udp_111" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "udp"
  port_range_min    = 111
  port_range_max    = 111
  remote_group_id   = openstack_networking_secgroup_v2.web_sg.id
  security_group_id = openstack_networking_secgroup_v2.nfs_sg.id
}

# -------------------------
# Ports
# -------------------------

resource "openstack_networking_port_v2" "web_ports" {
  count      = var.web_instance_count
  name       = "${var.instance_name_prefix}-web-port-${count.index + 1}"
  network_id = openstack_networking_network_v2.network_1.id

  security_group_ids = [
    openstack_networking_secgroup_v2.web_sg.id
  ]

  fixed_ip {
    subnet_id = openstack_networking_subnet_v2.subnet_1.id
  }
}

resource "openstack_networking_port_v2" "lb_port" {
  name       = "${var.instance_name_prefix}-lb-port"
  network_id = openstack_networking_network_v2.network_1.id

  security_group_ids = [
    openstack_networking_secgroup_v2.lb_sg.id
  ]

  fixed_ip {
    subnet_id = openstack_networking_subnet_v2.subnet_1.id
  }
}

resource "openstack_networking_port_v2" "nfs_port" {
  name       = "${var.instance_name_prefix}-nfs-port"
  network_id = openstack_networking_network_v2.network_1.id

  security_group_ids = [
    openstack_networking_secgroup_v2.nfs_sg.id
  ]
  
  fixed_ip {
    subnet_id = openstack_networking_subnet_v2.subnet_1.id
  }
}

# -------------------------
# Floating IP for LB
# -------------------------

resource "openstack_networking_floatingip_v2" "lb_fip" {
  pool = var.external_network_name
}

resource "openstack_networking_floatingip_associate_v2" "lb_assoc" {
  floating_ip = openstack_networking_floatingip_v2.lb_fip.address
  port_id     = openstack_networking_port_v2.lb_port.id
}

# Optional floating IP for NFS if direct admin access is needed
resource "openstack_networking_floatingip_v2" "nfs_fip" {
  pool = var.external_network_name
}

resource "openstack_networking_floatingip_associate_v2" "nfs_assoc" {
  floating_ip = openstack_networking_floatingip_v2.nfs_fip.address
  port_id     = openstack_networking_port_v2.nfs_port.id
}

# Optional floating IPs for web servers if needed for Ansible/SSH
resource "openstack_networking_floatingip_v2" "web_fips" {
  count = var.web_instance_count
  pool  = var.external_network_name
}

resource "openstack_networking_floatingip_associate_v2" "web_assoc" {
  count       = var.web_instance_count
  floating_ip = openstack_networking_floatingip_v2.web_fips[count.index].address
  port_id     = openstack_networking_port_v2.web_ports[count.index].id
}

# -------------------------
# Compute Instances
# -------------------------

resource "openstack_compute_instance_v2" "web" {
  count       = var.web_instance_count
  name        = "${var.instance_name_prefix}-web-${count.index + 1}"
  flavor_name = var.flavor_web
  image_name  = var.image_name
  key_pair    = var.keypair_name

  network {
    port = openstack_networking_port_v2.web_ports[count.index].id
  }

  user_data = file("${path.module}/cloud-init/wait-for-ansible.yaml")
}

resource "openstack_compute_instance_v2" "lb" {
  name        = "${var.instance_name_prefix}-lb-1"
  flavor_name = var.flavor_lb
  image_name  = var.image_name
  key_pair    = var.keypair_name

  network {
    port = openstack_networking_port_v2.lb_port.id
  }

  user_data = file("${path.module}/cloud-init/wait-for-ansible.yaml")
}

resource "openstack_compute_instance_v2" "nfs" {
  name        = "${var.instance_name_prefix}-nfs-1"
  flavor_name = var.flavor_nfs
  image_name  = var.image_name
  key_pair    = var.keypair_name

  network {
    port = openstack_networking_port_v2.nfs_port.id
  }

  user_data = file("${path.module}/cloud-init/wait-for-ansible.yaml")
}

# -------------------------
# Block Storage Volume for NFS
# -------------------------

#resource "openstack_blockstorage_volume_v3" "nfs_data" {
#  name = "${var.instance_name_prefix}-nfs-data"
#  size = var.volume_size
#}

#resource "openstack_compute_volume_attach_v2" "nfs_attach" {
#  instance_id = openstack_compute_instance_v2.nfs.id
#  volume_id   = openstack_blockstorage_volume_v3.nfs_data.id
#}

# -------------------------
# Render Ansible Inventory
# -------------------------

resource "local_file" "ansible_inventory" {
  filename = "${path.module}/../ansible/inventory.ini"
  content = templatefile("${path.module}/ansible_inventory.tpl", {
    web_hosts          = openstack_networking_floatingip_v2.web_fips[*].address
    web_private_ips = [
      for port in openstack_networking_port_v2.web_ports : port.all_fixed_ips[0]
    ]
    lb_host            = openstack_networking_floatingip_v2.lb_fip.address
    lb_private_ip      = openstack_networking_port_v2.lb_port.all_fixed_ips[0]
    nfs_host           = openstack_networking_floatingip_v2.nfs_fip.address
    nfs_private_ip     = openstack_networking_port_v2.nfs_port.all_fixed_ips[0]
    ansible_user       = var.ansible_user
    private_key_path   = var.private_key_path
    nfs_export_path    = var.nfs_export_path
    web_mount_path     = var.web_mount_path
  })
}