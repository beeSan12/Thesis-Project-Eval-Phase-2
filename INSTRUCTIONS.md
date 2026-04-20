# Instructions

Below is a complete example stack that uses Terraform to provision the OpenStack infrastructure and Ansible to configure the instances.

I am assuming you already have these OpenStack resources available:

- an image
- a flavor
- an SSH keypair
- one private network + subnet
- one external network for floating IP access

I am also assuming only the load balancer gets a floating IP, while the web servers stay private.

## Project structure

```bash
openstack-lb-webapp/
├── terraform/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── terraform.tfvars.example
│   └── versions.tf
└── ansible/
    ├── ansible.cfg
    ├── inventory.ini
    ├── group_vars/
    │   └── all.yml
    ├── site.yml
    ├── templates/
    │   ├── index.html.j2
    │   ├── nginx-web.conf.j2
    │   └── nginx-lb.conf.j2
    └── roles/
        ├── webserver/
        │   └── tasks/
        │       └── main.yml
        └── loadbalancer/
            └── tasks/
                └── main.yml
```

## Terraform configurations

**terraform/versions.tf**

```hcl
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    openstack = {
      source  = "terraform-provider-openstack/openstack"
      version = "~> 1.54"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}
```

**terraform/variables.tf**

```hcl
variable "auth_url" {
  description = "OpenStack identity endpoint"
  type        = string
  sensitive   = true
}

variable "application_credential_id" {
  description = "OpenStack application credential ID"
  type        = string
  sensitive   = true
}

variable "application_credential_secret" {
  description = "OpenStack application credential secret"
  type        = string
  sensitive   = true
}

variable "region" {
  description = "OpenStack region"
  type        = string
}

variable "image_name" {
  description = "Image to use for all instances"
  type        = string
}

variable "flavor_name" {
  description = "Flavor to use for all instances"
  type        = string
}

variable "keypair_name" {
  description = "Existing OpenStack keypair name"
  type        = string
}

variable "private_network_name" {
  description = "Private network name"
  type        = string
}

variable "private_subnet_cidr" {
  description = "CIDR of the private subnet"
  type        = string
}

variable "external_network_name" {
  description = "External network for floating IPs"
  type        = string
}

variable "ssh_allowed_cidr" {
  description = "CIDR allowed to SSH"
  type        = string
  default     = "0.0.0.0/0"
}

variable "web_http_port" {
  description = "Internal HTTP port used by web servers"
  type        = number
  default     = 80
}

variable "lb_http_port" {
  description = "External HTTP port exposed by load balancer"
  type        = number
  default     = 8082
}

variable "instance_names" {
  description = "Names of VMs to create"
  type = object({
    web1 = string
    web2 = string
    lb   = string
  })
  default = {
    web1 = "webserver1"
    web2 = "webserver2"
    lb   = "loadbalancer"
  }
}

variable "ssh_private_key_path" {
  description = "Path to private SSH key used by Ansible"
  type        = string
}
```

**terraform/main.tf**

```hcl
provider "openstack" {
  auth_url                      = var.auth_url
  application_credential_id     = var.application_credential_id
  application_credential_secret = var.application_credential_secret
  region                        = var.region
}

data "openstack_networking_network_v2" "private" {
  name = var.private_network_name
}

data "openstack_networking_network_v2" "external" {
  name = var.external_network_name
}

resource "openstack_networking_secgroup_v2" "web_sg" {
  name        = "web-sg"
  description = "Security group for web servers"
}

resource "openstack_networking_secgroup_rule_v2" "web_ssh_ingress" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = var.ssh_allowed_cidr
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
}

resource "openstack_networking_secgroup_rule_v2" "web_http_internal_ingress" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = var.web_http_port
  port_range_max    = var.web_http_port
  remote_ip_prefix  = var.private_subnet_cidr
  security_group_id = openstack_networking_secgroup_v2.web_sg.id
}

resource "openstack_networking_secgroup_v2" "lb_sg" {
  name        = "lb-sg"
  description = "Security group for load balancer"
}

resource "openstack_networking_secgroup_rule_v2" "lb_ssh_ingress" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = var.ssh_allowed_cidr
  security_group_id = openstack_networking_secgroup_v2.lb_sg.id
}

resource "openstack_networking_secgroup_rule_v2" "lb_http_ingress" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = var.lb_http_port
  port_range_max    = var.lb_http_port
  remote_ip_prefix  = "0.0.0.0/0"
  security_group_id = openstack_networking_secgroup_v2.lb_sg.id
}

resource "openstack_compute_instance_v2" "web1" {
  name            = var.instance_names.web1
  image_name      = var.image_name
  flavor_name     = var.flavor_name
  key_pair        = var.keypair_name
  security_groups = [openstack_networking_secgroup_v2.web_sg.name]

  network {
    uuid = data.openstack_networking_network_v2.private.id
  }
}

resource "openstack_compute_instance_v2" "web2" {
  name            = var.instance_names.web2
  image_name      = var.image_name
  flavor_name     = var.flavor_name
  key_pair        = var.keypair_name
  security_groups = [openstack_networking_secgroup_v2.web_sg.name]

  network {
    uuid = data.openstack_networking_network_v2.private.id
  }
}

resource "openstack_compute_instance_v2" "lb" {
  name            = var.instance_names.lb
  image_name      = var.image_name
  flavor_name     = var.flavor_name
  key_pair        = var.keypair_name
  security_groups = [openstack_networking_secgroup_v2.lb_sg.name]

  network {
    uuid = data.openstack_networking_network_v2.private.id
  }
}

resource "openstack_networking_floatingip_v2" "lb_fip" {
  pool = var.external_network_name
}

resource "openstack_compute_floatingip_associate_v2" "lb_fip_assoc" {
  floating_ip = openstack_networking_floatingip_v2.lb_fip.address
  instance_id = openstack_compute_instance_v2.lb.id
}

locals {
  web1_private_ip = openstack_compute_instance_v2.web1.network[0].fixed_ip_v4
  web2_private_ip = openstack_compute_instance_v2.web2.network[0].fixed_ip_v4
  lb_private_ip   = openstack_compute_instance_v2.lb.network[0].fixed_ip_v4
  lb_public_ip    = openstack_networking_floatingip_v2.lb_fip.address
}

resource "local_file" "ansible_inventory" {
  filename = "${path.module}/../ansible/inventory.ini"
  content  = <<-EOT
[webservers]
${var.instance_names.web1} ansible_host=${local.web1_private_ip} ansible_user=ubuntu
${var.instance_names.web2} ansible_host=${local.web2_private_ip} ansible_user=ubuntu

[loadbalancer]
${var.instance_names.lb} ansible_host=${local.lb_public_ip} ansible_user=ubuntu

[all:vars]
ansible_ssh_private_key_file=${var.ssh_private_key_path}
ansible_ssh_common_args='-o ProxyCommand="ssh -W %h:%p -i ${var.ssh_private_key_path} -o StrictHostKeyChecking=no ubuntu@${local.lb_public_ip}" -o StrictHostKeyChecking=no'
web1_private_ip=${local.web1_private_ip}
web2_private_ip=${local.web2_private_ip}
EOT
}

resource "local_file" "ansible_group_vars" {
  filename = "${path.module}/../ansible/group_vars/all.yml"
  content  = <<-EOT
web_http_port: ${var.web_http_port}
lb_http_port: ${var.lb_http_port}
upstream_servers:
  - { name: "${var.instance_names.web1}", ip: "${local.web1_private_ip}", port: ${var.web_http_port} }
  - { name: "${var.instance_names.web2}", ip: "${local.web2_private_ip}", port: ${var.web_http_port} }
EOT
}
```

**terraform/outputs.tf**

```hcl
output "webserver1_private_ip" {
  value = openstack_compute_instance_v2.web1.network[0].fixed_ip_v4
}

output "webserver2_private_ip" {
  value = openstack_compute_instance_v2.web2.network[0].fixed_ip_v4
}

output "loadbalancer_private_ip" {
  value = openstack_compute_instance_v2.lb.network[0].fixed_ip_v4
}

output "loadbalancer_public_ip" {
  value = openstack_networking_floatingip_v2.lb_fip.address
}

output "load_balancer_url" {
  value = "http://${openstack_networking_floatingip_v2.lb_fip.address}:${var.lb_http_port}"
}
```

**terraform/terraform.tfvars.example**

```hcl
auth_url                      = "https://openstack.example.com:5000/v3"
application_credential_id     = "REPLACE_ME"
application_credential_secret = "REPLACE_ME"
region                        = "RegionOne"

image_name            = "Ubuntu-22.04"
flavor_name           = "m1.small"
keypair_name          = "my-key"
private_network_name  = "private-net"
private_subnet_cidr   = "10.0.1.0/24"
external_network_name = "public"
ssh_allowed_cidr      = "203.0.113.10/32"

ssh_private_key_path = "~/.ssh/my-key.pem"

web_http_port = 80
lb_http_port  = 8082
```

## Ansible configuration

**ansible/ansible.cfg**

```hcl
[defaults]
inventory = inventory.ini
host_key_checking = False
retry_files_enabled = False
stdout_callback = yaml
interpreter_python = auto_silent
```

**ansible/site.yml**

```hcl
---
- name: Configure web servers
  hosts: webservers
  become: true
  roles:
    - webserver

- name: Configure load balancer
  hosts: loadbalancer
  become: true
  roles:
    - loadbalancer
```

**ansible/roles/webserver/tasks/main.yml**

```YAML
---
- name: Install nginx
  apt:
    name: nginx
    state: present
    update_cache: true

- name: Deploy nginx site config for web server
  template:
    src: nginx-web.conf.j2
    dest: /etc/nginx/sites-available/default
    owner: root
    group: root
    mode: "0644"
  notify: Restart nginx

- name: Deploy distinct index page
  template:
    src: index.html.j2
    dest: /var/www/html/index.html
    owner: root
    group: root
    mode: "0644"
  notify: Restart nginx

- name: Ensure nginx is enabled and started
  service:
    name: nginx
    state: started
    enabled: true

- name: Flush handlers
  meta: flush_handlers

- name: Define nginx restart handler
  blockinfile:
    path: /tmp/ansible-handler-placeholder
    create: true
    block: ""
  changed_when: false
  notify: Restart nginx
```

**ansible/roles/webserver/handlers/main.yml**

```YAML
---
- name: Restart nginx
  service:
    name: nginx
    state: restarted
```

**ansible/roles/loadbalancer/tasks/main.yml**

```YAML
---
- name: Install nginx
  apt:
    name: nginx
    state: present
    update_cache: true

- name: Deploy nginx load balancer config
  template:
    src: nginx-lb.conf.j2
    dest: /etc/nginx/sites-available/default
    owner: root
    group: root
    mode: "0644"
  notify: Restart nginx

- name: Ensure nginx is enabled and started
  service:
    name: nginx
    state: started
    enabled: true

- name: Flush handlers
  meta: flush_handlers
```

**ansible/roles/loadbalancer/handlers/main.yml**

```YAML
---
- name: Restart nginx
  service:
    name: nginx
    state: restarted
```

## nginx configuration

### Web server nginx template

**ansible/templates/nginx-web.conf.j2**

```Nginx
server {
    listen {{ web_http_port }};
    listen [::]:{{ web_http_port }};

    server_name _;

    root /var/www/html;
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }
}
```

### Web server HTML template

**ansible/templates/index.html.j2**

```HTML
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>{{ inventory_hostname }}</title>
</head>
<body>
    <h1>Hello from {{ inventory_hostname }}</h1>
    <p>This response was served by {{ inventory_hostname }}</p>
</body>
</html>
```

### Load balancer nginx template

**ansible/templates/nginx-lb.conf.j2**

```Nginx
upstream backend {
{% for server in upstream_servers %}
    server {{ server.ip }}:{{ server.port }};
{% endfor %}
}

server {
    listen {{ lb_http_port }};
    listen [::]:{{ lb_http_port }};

    server_name _;

    location / {
        proxy_pass http://backend;
        proxy_http_version 1.1;

        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

This uses nginx’s default round-robin behavior because no alternative balancing method is specified in the upstream block.

## Deployment instructions

**1. Prepare Terraform variables**

Copy the example file and fill in your environment values:

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
```

Do not commit terraform.tfvars if it contains secrets.

You can also use environment variables instead of storing secrets in files:

```bash
export TF_VAR_auth_url="https://openstack.example.com:5000/v3"
export TF_VAR_application_credential_id="..."
export TF_VAR_application_credential_secret="..."
```

**2. Initialize and apply Terraform**

```bash
terraform init
terraform apply
```

This will:

create _webserver1_, _webserver2_, and _loadbalancer_
create security groups
assign a floating IP only to _loadbalancer_
generate:
_../ansible/inventory.ini_
_../ansible/group_vars/all.yml_

**3. Run Ansible**

```bash
cd ../ansible
ansible-playbook site.yml
```

## Verification steps

### Verify security posture

From outside the OpenStack private network:

- _loadbalancer_ should be reachable on port _8082_
- _loadbalancer_ should not expose port _80_
- _webserver1_ and _webserver2_ should not be directly reachable on port _80_

Examples:

```bash
nc -zv <LB_FLOATING_IP> 8082
nc -zv <LB_FLOATING_IP> 80
```

The first should succeed, the second should fail.

Because the web servers have no floating IPs and only allow HTTP from the private subnet, they are not externally exposed on port 80.

### Verify nginx on web servers

SSH to the load balancer, then curl the web servers privately:

```bash
ssh -i ~/.ssh/my-key.pem ubuntu@<LB_FLOATING_IP>

curl http://<WEB1_PRIVATE_IP>:80
curl http://<WEB2_PRIVATE_IP>:80
```

You should see distinct pages showing:

- _Hello from webserver1_
- _Hello from webserver2_

### Verify load balancing behavior

From your workstation:

```bash
curl http://<LB_FLOATING_IP>:8082
curl http://<LB_FLOATING_IP>:8082
curl http://<LB_FLOATING_IP>:8082
curl http://<LB_FLOATING_IP>:8082
```

Because nginx uses round-robin by default, responses should alternate between the two backend servers over repeated requests.

A loop makes this clearer:

```bash
for i in {1..10}; do curl -s http://<LB_FLOATING_IP>:8082 | grep Hello; done
```

You should see both _webserver1_ and _webserver2_ appear across requests.

## Why this satisfies the constraints

- Three VMs provisioned: webserver1, webserver2, loadbalancer
- Ports defined once and reused:
  - Terraform variables: web_http_port, lb_http_port
  - propagated into Ansible group_vars/all.yml
- No hardcoded credentials:
  - OpenStack auth comes from variables or environment variables
  - SSH key path is configurable
- Web servers not directly externally reachable on port 80:
  - no floating IPs on web servers
  - security group only allows HTTP from private subnet CIDR
- Load balancer does not expose port 80:
  - only port 8082 is opened in security groups
  - nginx on LB listens only on 8082

## Optional improvement

A more production-like variant would use:

- a bastion host instead of SSH ProxyCommand through the load balancer
- cloud-init for initial user creation and package bootstrap
- an OpenStack dynamic inventory plugin for Ansible
- health checks in nginx upstream config
- TLS termination on the load balancer

I can also turn this into a single ready-to-run repository layout with exact file contents for copy-paste.
