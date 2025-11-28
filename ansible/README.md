# Ansible Playbooks for Weather App

This directory contains Ansible playbooks for deploying the Weather App to various platforms.

## Quick Start

### 1. Install Prerequisites

```bash
# Install Ansible
pip install ansible

# Install required collections
cd ansible
ansible-galaxy collection install -r requirements.yml
```

### 2. Choose Your Deployment Method

#### Docker Compose (Easiest)
```bash
ansible-playbook playbook-docker-deploy.yml
```

#### Direct Docker
```bash
ansible-playbook playbook-docker-direct.yml
```

#### Kubernetes
```bash
ansible-playbook playbook-full-deploy.yml
```

## Available Playbooks

### Docker Deployment

| Playbook | Description |
|----------|-------------|
| `playbook-docker-deploy.yml` | Deploy using Docker Compose |
| `playbook-docker-undeploy.yml` | Remove Docker Compose deployment |
| `playbook-docker-direct.yml` | Deploy using Docker directly (no Compose) |
| `playbook-docker-direct-undeploy.yml` | Remove direct Docker deployment |
| `playbook-docker-build.yml` | Build Docker images only |

### Kubernetes Deployment

| Playbook | Description |
|----------|-------------|
| `playbook-k8s-deploy.yml` | Deploy to Kubernetes |
| `playbook-k8s-undeploy.yml` | Remove from Kubernetes |
| `playbook-full-deploy.yml` | Build images + Deploy to Kubernetes |

## Usage Examples

### Deploy with Docker Compose
```bash
ansible-playbook playbook-docker-deploy.yml
```

### Deploy with Custom Ports
```bash
ansible-playbook playbook-docker-direct.yml \
  -e "frontend_port=8080" \
  -e "backend_port=9091"
```

### Deploy to Kubernetes
```bash
ansible-playbook playbook-full-deploy.yml
```

### Undeploy Everything
```bash
# Docker Compose
ansible-playbook playbook-docker-undeploy.yml

# Kubernetes
ansible-playbook playbook-k8s-undeploy.yml
```

## Configuration

### Inventory

Edit `inventory.ini` to add remote hosts:
```ini
[docker_hosts]
server1 ansible_host=192.168.1.100 ansible_user=ubuntu
```

### Variables

Override default variables:
```bash
ansible-playbook playbook-docker-deploy.yml \
  -e "compose_file=/custom/path/docker-compose.yml" \
  -e "project_name=my-app"
```

## Documentation

- [Docker Deployment Guide](../ANSIBLE-DOCKER-DEPLOYMENT.md)
- [Kubernetes Deployment Guide](../K8S-ANSIBLE-DEPLOYMENT.md)
- [Quick Start Guide](../QUICK-START.md)

