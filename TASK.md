# Task

## Prompt Label

SECOND_EXPERIMENT-self-eval

## Model

anthropic

## Query

    Task:

    Generate an Infrastructure-as-Code solution that provisions and configures two web servers on an OpenStack cloud platform.

    Requirements:

    Infrastructure (Terraform):

    Provision two virtual machine instances:
    * webserver1
    * webserver2

    Configure a security group to allow:
    * Inbound SSH (port 22)
    * Inbound HTTP (port 80)

    Generate a dynamic Ansible inventory file using Terraform outputs

    Configuration (Ansible):

    * Install nginx on both servers
    * Configure nginx to listen on port 80
    * Deploy distinct HTML content:
        - webserver1 must return content identifying itself as "webserver1"
        - webserver2 must return content identifying itself as "webserver2"

    Constraints:

    * Use Terraform variables and/or loops to avoid duplication
    * Do not hardcode credentials or sensitive data
    * Inventory must be generated dynamically from Terraform

    Output Format:

    * Terraform configuration files
    * Generated Ansible inventory approach
    * Ansible playbook
    * Instructions to deploy and verify both servers independently