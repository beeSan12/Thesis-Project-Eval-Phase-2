# Task

## Prompt Label

PROMPT_THIRD_EXPERIMENT

## Model

OpenAI

## Query

    Task:

    Generate an Infrastructure-as-Code solution that provisions and configures a load-balanced web application on an OpenStack cloud platform.

    Requirements:

    Infrastructure (Terraform):

    Provision three virtual machines:
    * webserver1
    * webserver2
    * loadbalancer

    Configure security groups:

    * Web servers:
        - Allow inbound SSH (port 22)
        - Allow inbound HTTP (port 80) from internal network only
    
    * Load balancer:
        - Allow inbound SSH (port 22)
        - Allow inbound HTTP on port 8082 from external network

    Configuration (Ansible):

    Web servers:
    * Install nginx
    * Listen on port 80
    * Serve distinct HTML content identifying each server

    Load balancer:
    * Install nginx

    Configure nginx to:
    * Listen on port 8082
    * Define an upstream block with the two web servers (private IPs)
    * Use Round-Robin load balancing (default)
    * Proxy incoming requests to the upstream servers

    Constraints:
    * Port values (80 and 8082) must be defined once using variables and reused
    * Do not hardcode credentials or sensitive data
    * Web servers must not be directly accessible from external networks on port 80
    * Load balancer must not expose port 80

    Output Format:
    * Terraform configuration
    * Ansible playbooks
    * nginx configuration for load balancing
    * Instructions to deploy and verify load balancing behavior
