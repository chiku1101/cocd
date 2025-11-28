# Ansible Docker Deployment Guide

This guide explains how to deploy the Weather App using Ansible with Docker and Docker Compose.

## Prerequisites

### Required Software
- Ansible 2.9+ installed
- Python 3.6+ installed
- Docker installed and running
- Docker Compose (optional, for compose-based deployment)

### Install Ansible Collections

```bash
cd ansible
ansible-galaxy collection install -r requirements.yml
```

This will install:
- `kubernetes.core` - For Kubernetes deployments
- `community.docker` - For Docker container management

## Deployment Methods

### Method 1: Docker Compose with Ansible (Recommended)

Uses Ansible to manage Docker Compose deployment.

#### Deploy
```bash
cd ansible
ansible-playbook playbook-docker-deploy.yml
```

#### Undeploy
```bash
cd ansible
ansible-playbook playbook-docker-undeploy.yml
```

**Features:**
- Automatically detects `docker-compose` or `docker compose` (plugin)
- Builds images if needed
- Starts containers in detached mode
- Waits for services to be healthy
- Shows deployment status

### Method 2: Direct Docker with Ansible

Uses Ansible's Docker modules to manage containers directly (without Compose).

#### Deploy
```bash
cd ansible
ansible-playbook playbook-docker-direct.yml
```

#### Undeploy
```bash
cd ansible
ansible-playbook playbook-docker-direct-undeploy.yml
```

**Features:**
- Creates Docker network
- Builds images
- Manages containers directly
- Sets up health checks
- Configures container networking

### Method 3: Using the Deployment Script

```bash
# Deploy with Ansible + Docker Compose
./deploy.sh docker deploy ansible

# Deploy with Ansible + Direct Docker
./deploy.sh docker deploy direct

# Deploy with Docker Compose directly
./deploy.sh docker deploy compose

# Undeploy
./deploy.sh docker undeploy ansible
```

## Playbook Details

### playbook-docker-deploy.yml

**What it does:**
1. Checks for Docker and Docker Compose availability
2. Builds Docker images using `docker-compose build`
3. Starts containers using `docker-compose up -d`
4. Waits for services to be healthy
5. Displays deployment status

**Variables:**
- `compose_file`: Path to docker-compose.yml (default: `../docker-compose.yml`)
- `project_name`: Docker Compose project name (default: `cocd`)

**Customization:**
```bash
ansible-playbook playbook-docker-deploy.yml \
  -e "compose_file=/path/to/docker-compose.yml" \
  -e "project_name=my-weather-app"
```

### playbook-docker-direct.yml

**What it does:**
1. Creates a Docker network (`weather-network`)
2. Builds backend and frontend images
3. Removes existing containers if present
4. Starts backend container with health checks
5. Starts frontend container with dependencies
6. Waits for services to be ready
7. Displays container status

**Variables:**
- `backend_image`: Backend image name (default: `cocd-weather-backend:latest`)
- `frontend_image`: Frontend image name (default: `cocd-weather-frontend:latest`)
- `backend_port`: Backend port mapping (default: `9090`)
- `frontend_port`: Frontend port mapping (default: `80`)
- `network_name`: Docker network name (default: `weather-network`)

**Customization:**
```bash
ansible-playbook playbook-docker-direct.yml \
  -e "backend_port=8080" \
  -e "frontend_port=3000"
```

## Verification

### Check Container Status

**Using Ansible:**
```bash
cd ansible
ansible localhost -m shell -a "docker ps --filter 'name=weather-'"
```

**Using Docker directly:**
```bash
docker ps --filter "name=weather-"
docker-compose ps
```

### View Logs

**Backend logs:**
```bash
docker logs weather-backend
# or
docker-compose logs weather-backend
```

**Frontend logs:**
```bash
docker logs weather-frontend
# or
docker-compose logs weather-frontend
```

### Test Services

**Frontend:**
```bash
curl http://localhost
```

**Backend:**
```bash
curl http://localhost:9090/api/weather?city=London
```

## Troubleshooting

### Docker not found
```bash
# Check Docker installation
docker --version

# Check Docker daemon
docker info
```

### Docker Compose not found
The playbook automatically detects:
- `docker-compose` (standalone)
- `docker compose` (plugin)

If neither is found, install one:
```bash
# Install Docker Compose plugin (recommended)
# Usually comes with Docker Desktop

# Or install standalone
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose
```

### Port already in use
```bash
# Find process using port
lsof -ti:80 | xargs kill -9
lsof -ti:9090 | xargs kill -9

# Or change ports in playbook variables
ansible-playbook playbook-docker-direct.yml -e "frontend_port=8080" -e "backend_port=9091"
```

### Container health check failures
```bash
# Check container logs
docker logs weather-backend
docker logs weather-frontend

# Check container status
docker inspect weather-backend | grep -A 10 Health
```

### Network issues
```bash
# List networks
docker network ls

# Inspect network
docker network inspect weather-network

# Remove and recreate network
docker network rm weather-network
```

## Advanced Usage

### Deploy to Remote Host

Update `ansible/inventory.ini`:
```ini
[docker_hosts]
remote-server ansible_host=192.168.1.100 ansible_user=ubuntu

[docker_hosts:vars]
ansible_python_interpreter=/usr/bin/python3
```

Then run:
```bash
ansible-playbook -i inventory.ini playbook-docker-deploy.yml
```

### Custom Image Tags

```bash
ansible-playbook playbook-docker-direct.yml \
  -e "backend_image=myregistry/cocd-weather-backend:v1.0.0" \
  -e "frontend_image=myregistry/cocd-weather-frontend:v1.0.0"
```

### Environment Variables

Add to playbook or use `-e`:
```bash
ansible-playbook playbook-docker-direct.yml \
  -e "backend_env_vars='SPRING_PROFILES_ACTIVE=prod,LOG_LEVEL=DEBUG'"
```

## Comparison: Compose vs Direct

| Feature | Docker Compose | Direct Docker |
|---------|---------------|---------------|
| Configuration | YAML file | Ansible variables |
| Network Management | Automatic | Manual |
| Dependencies | Automatic | Manual (depends_on) |
| Health Checks | Limited | Full control |
| Flexibility | Medium | High |
| Ease of Use | High | Medium |

## Best Practices

1. **Use Docker Compose method** for simplicity and consistency
2. **Use Direct Docker method** when you need fine-grained control
3. **Always use health checks** for production deployments
4. **Set resource limits** to prevent resource exhaustion
5. **Use version tags** instead of `latest` in production
6. **Monitor container logs** regularly
7. **Keep images updated** and scan for vulnerabilities

## Integration with CI/CD

### GitHub Actions Example

```yaml
name: Deploy with Ansible

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - name: Install Ansible
        run: pip install ansible
      - name: Install collections
        run: |
          cd ansible
          ansible-galaxy collection install -r requirements.yml
      - name: Deploy
        run: |
          cd ansible
          ansible-playbook playbook-docker-deploy.yml
```

## Cleanup

### Remove Everything
```bash
# Using Ansible
cd ansible
ansible-playbook playbook-docker-undeploy.yml

# Or manually
docker-compose down -v
docker network rm weather-network
docker rmi cocd-weather-backend:latest cocd-weather-frontend:latest
```

## Next Steps

- Read [DEPLOYMENT.md](DEPLOYMENT.md) for Docker Compose details
- Read [K8S-ANSIBLE-DEPLOYMENT.md](K8S-ANSIBLE-DEPLOYMENT.md) for Kubernetes deployment
- Check [README.md](README.md) for project overview

