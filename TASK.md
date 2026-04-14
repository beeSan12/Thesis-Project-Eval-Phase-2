# Task

## Prompt Label

FIRST_EXPERIMENT-self-eval

## Model

openai

## Query

    Task:

    Generate an Infrastructure-as-Code solution that provisions and configures a single web server on an OpenStack cloud platform.

    Requirements:

    Infrastructure (Terraform):

    Provision one virtual machine instance

    Configure a security group to allow:
    * Inbound SSH (port 22)
    * Inbound HTTP (port 80)

    Use variables for:
    * SSH key name
    * Path to private key (identity file)

    Configuration (Ansible):

    Install nginx using the system package manager

    Configure nginx to:
    * Run as a system service
    * Listen on port 80
    * Deploy a static HTML file at '/var/www/html/index.html'

    Constraints:

    * Do not hardcode credentials, SSH keys, or user-specific values
    * All configurable values must be defined as variables

    Output Format:

    * Terraform configuration files
    * Ansible playbook
    * Instructions to execute deployment and verify access via HTTP
