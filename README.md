# Weather App - Multi-Deployment Setup

A full-stack weather application with frontend (React + Vite) and backend (Spring Boot) that can be deployed using Docker Compose, Kubernetes, or Ansible.

## Project Structure

```
.
├── weather_backend-main/     # Spring Boot backend
├── weather_frontend-main/     # React frontend
├── k8s/                      # Kubernetes manifests
├── ansible/                   # Ansible playbooks
├── docker-compose.yml        # Docker Compose configuration
├── deploy.sh                 # Quick deployment script
├── DEPLOYMENT.md                 # Docker deployment guide
├── K8S-ANSIBLE-DEPLOYMENT.md    # Kubernetes/Ansible guide
└── ANSIBLE-DOCKER-DEPLOYMENT.md  # Ansible Docker deployment guide
```

## Quick Start

### Docker Compose (Easiest)
```bash
docker-compose up -d --build
```
Access at: http://localhost

### Kubernetes with Ansible
```bash
# Install Ansible collections
cd ansible
ansible-galaxy collection install -r requirements.yml

# Deploy
ansible-playbook playbook-full-deploy.yml
```

### Using the deployment script
```bash
# Deploy to Kubernetes with Ansible
./deploy.sh k8s deploy ansible

# Deploy with Docker Compose (Ansible)
./deploy.sh docker deploy ansible

# Deploy with Docker Compose (direct)
./deploy.sh docker deploy compose

# Deploy with Direct Docker (Ansible)
./deploy.sh docker deploy direct

# Undeploy
./deploy.sh k8s undeploy
./deploy.sh docker undeploy
```

## Deployment Options

### 1. Docker Compose
See [DEPLOYMENT.md](DEPLOYMENT.md) for detailed instructions.

**Pros:**
- Simple and fast
- Great for development
- No cluster setup needed

**Cons:**
- Single machine only
- No auto-scaling
- Limited production features

### 2. Kubernetes
See [K8S-ANSIBLE-DEPLOYMENT.md](K8S-ANSIBLE-DEPLOYMENT.md) for detailed instructions.

**Pros:**
- Production-ready
- Auto-scaling
- High availability
- Service discovery
- Load balancing

**Cons:**
- Requires Kubernetes cluster
- More complex setup

### 3. Ansible
Ansible playbooks automate deployment to both Docker and Kubernetes.

**Deployment Options:**
- **Docker Compose**: `ansible-playbook playbook-docker-deploy.yml`
- **Direct Docker**: `ansible-playbook playbook-docker-direct.yml`
- **Kubernetes**: `ansible-playbook playbook-full-deploy.yml`

See [ANSIBLE-DOCKER-DEPLOYMENT.md](ANSIBLE-DOCKER-DEPLOYMENT.md) for Docker deployment details.

**Pros:**
- Infrastructure as Code
- Repeatable deployments
- Can manage multiple environments
- Idempotent operations
- Supports both Docker and Kubernetes

## Features

- **Backend**: Spring Boot REST API
  - Port: 9090
  - Health checks included
  - Configurable via ConfigMap and Secrets

- **Frontend**: React + Vite + Nginx
  - Port: 80
  - Production-optimized build
  - API proxy configuration

- **Kubernetes Features**:
  - Namespace isolation
  - ConfigMaps for configuration
  - Secrets for sensitive data
  - Deployments with replicas
  - Services (ClusterIP and LoadBalancer)
  - Optional Ingress
  - Health probes
  - Resource limits

## Requirements

### For Docker Compose
- Docker
- Docker Compose

### For Kubernetes
- Kubernetes cluster (Minikube, Kind, or cloud)
- kubectl
- Docker images built

### For Ansible
- Ansible 2.9+
- Python 3.6+
- Docker (for Docker deployments)
- Kubernetes Python client (for K8s deployments)
- Ansible collections: `kubernetes.core`, `community.docker`

## Accessing the Application

### Docker Compose
- Frontend: http://localhost
- Backend: http://localhost:9090/api/weather?city=London

### Kubernetes
- Port-forward: `kubectl port-forward -n weather-app svc/weather-frontend 80:80`
- LoadBalancer: Check service EXTERNAL-IP
- Ingress: Configured for `weather.local` (if ingress controller installed)

## Development

### Backend
```bash
cd weather_backend-main
./mvnw spring-boot:run
```

### Frontend
```bash
cd weather_frontend-main
npm install
npm run dev
```

## Configuration

### Environment Variables
- `WEATHERAPI_API_KEY`: Weather API key (stored in Kubernetes Secret)
- `SPRING_PROFILES_ACTIVE`: Spring profile (default: prod)

### CORS Configuration
Update CORS allowed origins in:
- Docker: `weather_backend-main/src/main/resources/application.properties`
- Kubernetes: `k8s/backend-configmap.yaml`

## Troubleshooting

### Docker Compose
```bash
# View logs
docker-compose logs -f

# Check status
docker-compose ps

# Restart services
docker-compose restart
```

### Kubernetes
```bash
# Check pods
kubectl get pods -n weather-app

# View logs
kubectl logs -n weather-app -l app=weather-backend
kubectl logs -n weather-app -l app=weather-frontend

# Describe resources
kubectl describe pod <pod-name> -n weather-app
```

## Cleanup

### Docker Compose
```bash
docker-compose down
docker-compose down -v  # Remove volumes
```

### Kubernetes
```bash
# Using Ansible
cd ansible
ansible-playbook playbook-k8s-undeploy.yml

# Using kubectl
kubectl delete namespace weather-app
```

### Docker (Ansible)
```bash
# Docker Compose
cd ansible
ansible-playbook playbook-docker-undeploy.yml

# Direct Docker
ansible-playbook playbook-docker-direct-undeploy.yml
```

## Security Notes

1. **API Keys**: Never commit real API keys to version control
2. **Secrets**: Use proper secrets management in production
3. **Images**: Scan images for vulnerabilities
4. **Network**: Consider network policies for pod-to-pod communication
5. **RBAC**: Configure proper role-based access control

## License

This project is for demonstration purposes.

