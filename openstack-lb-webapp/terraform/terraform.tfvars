auth_url                      = "https://openstack.example.com:5000/v3"
application_credential_id     = "REPLACE_ME"
application_credential_secret = "REPLACE_ME"
region                        = "RegionOne"

image_name            = "Ubuntu server 24.04.3 autoupgrade"
flavor_name           = "c1-r1-d10"
keypair_name          = "bs222eh-keypair"
private_network_name  = "private-net-gpt-raw"
subnet_name           = "subnet-gpt-raw"
private_subnet_cidr   = "192.168.199.0/24"
external_network_name = "public"
external_network_id   = "76879e07-c093-4a08-9664-c7aed800b723"
ssh_allowed_cidr      = "192.168.199.0/24"
web_sg_name           = "sg-gpt-raw"
lb_sg_name            = "lg_sg_gpt_raw"
port_name             = "port-gpt-raw"
web1_port_name        = "port1"
web2_port_name        = "port2"
router_name           = "router-gpt-raw"

ssh_private_key_path = "~/.ssh/keyfile"

web_http_port = 80
lb_http_port  = 8082