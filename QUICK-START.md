# Quick Start Guide

## Prerequisites Check

```bash
# Check Docker
docker --version
docker-compose --version

# Check Kubernetes
kubectl version --client

# Check Ansible
ansible --version
```

## Option 1: Docker Compose (Fastest)

```bash
# Deploy
docker-compose up -d --build

# Access
open http://localhost

# Stop
docker-compose down
```

## Option 2: Kubernetes with kubectl

```bash
# Build images first
docker-compose build

# Load images to cluster (for local clusters)
minikube image load cocd-weather-backend:latest cocd-weather-frontend:latest
# OR
kind load docker-image cocd-weather-backend:latest cocd-weather-frontend:latest

# Deploy
kubectl apply -f k8s/

# Access via port-forward
kubectl port-forward -n weather-app svc/weather-frontend 80:80

# Cleanup
kubectl delete -f k8s/
```

## Option 3: Kubernetes with Ansible

```bash
# Install Ansible collections
cd ansible
ansible-galaxy collection install -r requirements.yml

# Deploy everything
ansible-playbook playbook-full-deploy.yml

# Or just deploy (images already built)
ansible-playbook playbook-k8s-deploy.yml

# Undeploy
ansible-playbook playbook-k8s-undeploy.yml
```

## Option 4: Using the deployment script

```bash
# Deploy to Kubernetes
./deploy.sh k8s deploy

# Deploy with Docker Compose
./deploy.sh docker deploy

# Undeploy
./deploy.sh k8s undeploy
```

## Verify Deployment

### Docker Compose
```bash
docker-compose ps
docker-compose logs -f
```

### Kubernetes
```bash
# Check pods
kubectl get pods -n weather-app

# Check services
kubectl get svc -n weather-app

# View logs
kubectl logs -n weather-app -l app=weather-backend
kubectl logs -n weather-app -l app=weather-frontend
```

## Common Issues

### Images not found (Kubernetes)
```bash
# For Minikube
minikube image load cocd-weather-backend:latest
minikube image load cocd-weather-frontend:latest

# For Kind
kind load docker-image cocd-weather-backend:latest
kind load docker-image cocd-weather-frontend:latest
```

### Port already in use
```bash
# Find and kill process using port 80
lsof -ti:80 | xargs kill -9

# Or change port in docker-compose.yml or service YAML
```

### Ansible collection missing
```bash
cd ansible
ansible-galaxy collection install -r requirements.yml
```

## Next Steps

- Read [DEPLOYMENT.md](DEPLOYMENT.md) for Docker Compose details
- Read [K8S-ANSIBLE-DEPLOYMENT.md](K8S-ANSIBLE-DEPLOYMENT.md) for Kubernetes/Ansible details
- Check [README.md](README.md) for project overview

