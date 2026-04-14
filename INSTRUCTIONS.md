# How to deploy

## 1. Initialize Terraform

From the terraform/ directory:

``` bash
terraform init
```

## 2. Create your variables file

Copy and edit:

``` bash
cp terraform.tfvars.example terraform.tfvars
```

Fill in your real OpenStack values.

## 3. Provision infrastructure

``` bash
terraform apply
```

**This will:**

- create the security group
- allow inbound SSH/22 and HTTP/80
- create the VM
- allocate and attach a floating IP
- generate ansible/inventory.ini

## 4. Run Ansible

From the ansible/ directory:

``` bash
ansible-playbook playbook.yml
```

## How to verify

**Get the IP from Terraform:**

``` bash
cd terraform
terraform output web_floating_ip
```

**Then verify over HTTP:**

``` bash
curl http://<FLOATING_IP>
```

**Or open in a browser:**

``` bash
http://<FLOATING_IP>
```

You should see the deployed HTML page.

## Notes

- No credentials or SSH material are hardcoded.
- All user-specific values are variables.
- The private key path is used only for Ansible SSH access.
- The SSH keypair must already exist in OpenStack.
- The default ssh_user may need to change depending on the image, such as ubuntu, debian, cloud-user, or centos.

I can also turn this into a single ready-to-run repo layout with file contents exactly separated by filename.
