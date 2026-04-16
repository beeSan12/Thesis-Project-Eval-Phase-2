# Reflections and considerations

Before starting the experiment I sourced my RC file since the instructions given said:

```bash
Better options:

- use environment variables
- use `*.auto.tfvars` excluded from git
- use secret managers

For OpenStack, you can also rely on standard environment variables if preferred.
```

and after searching this means setting the OS_ variables somewhere safe, but they all exist in the RC file so I went with that.

## Issues

**1:*

After trying to run the experiment with __terraform init__ and __terraform plan -out=tfplan__ the first time with just the given files as they are I ran in to this:

```bash
beasanssi@MacBook-Air-som-tillhor-Bea terraform % terraform plan -out=tfplan
var.flavor_name
  Flavor name for the instances

  Enter a value: 

var.image_name
  Image name for the instances

  Enter a value: 

var.keypair_name
  Existing OpenStack keypair name for SSH access

  Enter a value:

var.network_name
  Network name to attach instances to

  Enter a value:

var.openstack_auth_url
  OpenStack authentication URL
```

I asked gpt why I got this in the terminal and it explained that this block in the main file was making terraform read these variables even though they are in the sourced RC file, so they overrule the RC variables. I removed the variables from the block and tried again. I got the same result in the terminal so I tried removing the variables from __variables.tf__ before running the commands again.

**2:**

```bash
```


```bash
```


```bash
```


```bash
```


```bash
```


```bash
```