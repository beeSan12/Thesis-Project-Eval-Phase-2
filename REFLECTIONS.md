# Reflections and Considerations

## Issues

When trying to run __terraform init__ I got these errors:

```bash
Initializing the backend...
╷
│ Error: Terraform encountered problems during initialisation, including problems
│ with the configuration, described below.
│ 
│ The Terraform configuration must be valid before initialization so that
│ Terraform can determine which modules and providers need to be installed.
│ 
│ 
╵
╷
│ Error: Invalid argument name
│ 
│   on main.tf line 5:
│    5: "openstack_networking_secgroup_v2" resource "openstack_networking_secgroup_v2" "web" {
│ 
│ Argument names must not be quoted.
╵
╷
│ Error: Invalid argument name
│ 
│   on outputs.tf line 5:
│    5:  "instance_name" output "instance_name" {
│ 
│ Argument names must not be quoted.
╵
╷
│ Error: Invalid argument name
│ 
│   on provider.tf line 16:
│   16:  "openstack" ">provider "openstack" {
│ 
│ Argument names must not be quoted.
╵
```

This was becaus in the generated IaC files the instructions looked like this e.g.:

```bash
 "auth_url" ">variable "auth_url" {
  description = "OpenStack identity endpoint. Prefer setting this via OS_AUTH_URL."
  type        = string
  default     = null
  sensitive   = true
}
```

This was only in the MD preview, which I used for creating all the files. In the normal MD there is no extra variable or extra citations.
