# Reflections

Started by setting up files in the generated structure. Also add GitLab CI/CD protected/masked variables before executing anything. After doing so I started running the commands in the instructions

## Issues

**1:**

```bash
beasanssi@MacBook-Air-som-tillhor-Bea terraform % terraform init
Initializing the backend...
╷
│ Error: address argument is required
│ 
│ 
╵
beasanssi@MacBook-Air-som-tillhor-Bea terraform % 
```
I needed to export all the variables from the instructions. To keep them safe I added them in an .env file and added that file to gitignore. I sourced the env file in the terminal and ran _terraform init_ again.

```bash
beasanssi@MacBook-Air-som-tillhor-Bea terraform % terraform init -reconfigure
Initializing the backend...

Successfully configured the backend "http"! Terraform will automatically
use this backend unless the backend configuration changes.
Initializing provider plugins...
- Finding terraform-provider-openstack/openstack versions matching "~> 1.54"...
- Finding hashicorp/local versions matching "~> 2.5"...
- Installing terraform-provider-openstack/openstack v1.54.1...
- Installed terraform-provider-openstack/openstack v1.54.1 (self-signed, key ID 4F80527A391BEFD2)
- Installing hashicorp/local v2.8.0...
- Installed hashicorp/local v2.8.0 (signed by HashiCorp)
Partner and community providers are signed by their developers.
If you'd like to know more about provider signing, you can read about it here:
https://developer.hashicorp.com/terraform/cli/plugins/signing
Terraform has created a lock file .terraform.lock.hcl to record the provider
selections it made above. Include this file in your version control repository
so that Terraform can guarantee to make the same selections by default when
you run "terraform init" in the future.

Terraform has been successfully initialized!

You may now begin working with Terraform. Try running "terraform plan" to see
any changes that are required for your infrastructure. All Terraform commands
should now work.

If you ever set or change modules or backend configuration for Terraform,
rerun this command to reinitialize your working directory. If you forget, other
commands will detect it and remind you to do so if necessary.
```

I then ran _terraform validate_

**2:**

```bash
beasanssi@MacBook-Air-som-tillhor-Bea terraform % terraform validate
╷
│ Error: Reference to undeclared input variable
│ 
│   on main.tf line 2, in provider "openstack":
│    2:   auth_url    = var.auth_url
│ 
│ An input variable with the name "auth_url" has not been declared. This variable can be declared with a variable "auth_url" {} block.
╵
╷
│ Error: Reference to undeclared input variable
│ 
│   on main.tf line 3, in provider "openstack":
│    3:   region      = var.region
│ 
│ An input variable with the name "region" has not been declared. This variable can be declared with a variable "region" {} block.
╵
╷
│ Error: Reference to undeclared input variable
│ 
│   on main.tf line 4, in provider "openstack":
│    4:   tenant_name = var.tenant_name
│ 
│ An input variable with the name "tenant_name" has not been declared. This variable can be declared with a variable "tenant_name" {} block.
╵
╷
│ Error: Reference to undeclared input variable
│ 
│   on main.tf line 5, in provider "openstack":
│    5:   user_name   = var.user_name
│ 
│ An input variable with the name "user_name" has not been declared. This variable can be declared with a variable "user_name" {} block.
╵
╷
│ Error: Reference to undeclared input variable
│ 
│   on main.tf line 6, in provider "openstack":
│    6:   password    = var.password
│ 
│ An input variable with the name "password" has not been declared. This variable can be declared with a variable "password" {} block.
```

I removed the variables from provider "openstack" in main.tf since I sourced the rc file from OpenStack. I then ran the validate again

```bash
Success! The configuration is valid.
```

**3:**

```bash
```

```bash
```

**4:**

```bash
```

```bash
```

**5:**

```bash
```

```bash
```

**6:**

```bash
```

```bash
```

**7:**

```bash
```

```bash
```

**8:**

```bash
```

```bash
```

**9:**

```bash
```

```bash
```
