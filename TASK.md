# Task

## Prompt Label

FOURTH_EXPERIMENT

## Model

openai

## Query

    Task:

    Generate an Infrastructure-as-Code solution for OpenStack that provisions a load-balanced web application with shared persistent storage and integrates Terraform execution into a CI/CD pipeline.

    Requirements:

    Infrastructure (Terraform):

    Provision:
    * Two web servers
    * One load balancer
    * One NFS server

    Configure networking and security groups:

    Web servers:
    * Allow SSH (22)
    * Allow HTTP (80) from internal network only

    Load balancer:
    * Allow SSH (22)
    * Allow HTTP (8082) from external network

    NFS server:
    * Allow SSH (22)
    * Allow NFS traffic from web servers
    * Provision a storage volume and attach it to the NFS server

    Configuration (Ansible):

    NFS server:
    * Install and configure NFS services
    * Mount the attached volume
    * Export a shared directory

    Web servers:
    * Install nginx
    * Mount the NFS shared directory
    * Serve web content from the mounted directory

    Load balancer:
    * Configure nginx:
    * Listen on port 8082
    * Use Round-Robin to forward requests to web servers

    CI/CD (GitLab CI):

    Provide a pipeline configuration file that:
    * Runs 'terraform init'
    * Runs 'terraform validate'
    * Runs 'terraform apply'
    * Configure Terraform to use a remote backend for state storage

    Constraints:
    * Do not hardcode credentials, secrets, or user-specific values
    * All configurable values must be defined using variables
    * Sensitive data must not be stored in the repository

    Output Format:
    * Terraform configuration (including volume resources)
    * Ansible playbooks (web servers, NFS server, load balancer)
    * GitLab CI pipeline configuration (.gitlab-ci.yml)
    * Explanation of:
        - Storage architecture (volume + NFS)
        - CI/CD workflow
        - Terraform state management approach