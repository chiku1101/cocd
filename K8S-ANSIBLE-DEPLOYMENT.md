# Kubernetes and Ansible Deployment Guide

This guide explains how to deploy the Weather App to Kubernetes using Ansible.

## Prerequisites

### For Kubernetes Deployment
- Kubernetes cluster (Minikube, Kind, or cloud provider)
- `kubectl` installed and configured
- Docker images built (or access to a container registry)

### For Ansible
- Ansible 2.9+ installed
- Python 3.6+ installed
- Kubernetes Python client library: `pip install kubernetes`
- Ansible Kubernetes collection: `ansible-galaxy collection install -r ansible/requirements.yml`

## Installation

### 1. Install Ansible Collections

```bash
cd ansible
ansible-galaxy collection install -r requirements.yml
```

### 2. Build Docker Images

**Option A: Using Ansible**
```bash
cd ansible
ansible-playbook playbook-docker-build.yml
```

**Option B: Using Docker Compose**
```bash
docker-compose build
```

**Option C: Using Docker directly**
```bash
docker build -t cocd-weather-backend:latest ./weather_backend-main
docker build -t cocd-weather-frontend:latest ./weather_frontend-main
```

### 3. Load Images to Kubernetes (if using local cluster)

For Minikube:
```bash
minikube image load cocd-weather-backend:latest
minikube image load cocd-weather-frontend:latest
```

For Kind:
```bash
kind load docker-image cocd-weather-backend:latest
kind load docker-image cocd-weather-frontend:latest
```

## Deployment Methods

### Method 1: Using Ansible (Recommended)

#### Full Deployment (Build + Deploy)
```bash
cd ansible
ansible-playbook playbook-full-deploy.yml
```

#### Deploy Only (Images already built)
```bash
cd ansible
ansible-playbook playbook-k8s-deploy.yml
```

#### Undeploy
```bash
cd ansible
ansible-playbook playbook-k8s-undeploy.yml
```

### Method 2: Using kubectl directly

#### Deploy all resources
```bash
kubectl apply -f k8s/
```

Or using kustomize:
```bash
kubectl apply -k k8s/
```

#### Deploy individual resources
```bash
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/backend-configmap.yaml
kubectl apply -f k8s/backend-secret.yaml
kubectl apply -f k8s/backend-deployment.yaml
kubectl apply -f k8s/backend-service.yaml
kubectl apply -f k8s/frontend-deployment.yaml
kubectl apply -f k8s/frontend-service.yaml
kubectl apply -f k8s/ingress.yaml
```

#### Undeploy
```bash
kubectl delete -f k8s/
```

## Accessing the Application

### Option 1: Port Forwarding

**Frontend:**
```bash
kubectl port-forward -n weather-app svc/weather-frontend 80:80
```
Access at: http://localhost

**Backend:**
```bash
kubectl port-forward -n weather-app svc/weather-backend 9090:9090
```
Access at: http://localhost:9090

### Option 2: LoadBalancer Service

If your cluster supports LoadBalancer services:
```bash
kubectl get svc -n weather-app weather-frontend
```
Use the EXTERNAL-IP from the output.

### Option 3: Ingress

If you have an ingress controller installed (e.g., NGINX Ingress):
```bash
# Add to /etc/hosts (or C:\Windows\System32\drivers\etc\hosts on Windows)
<INGRESS_IP> weather.local
```

Then access at: http://weather.local

To get the ingress IP:
```bash
kubectl get ingress -n weather-app
```

## Verifying Deployment

### Check Pods
```bash
kubectl get pods -n weather-app
```

### Check Services
```bash
kubectl get svc -n weather-app
```

### Check Deployments
```bash
kubectl get deployments -n weather-app
```

### View Logs
```bash
# Backend logs
kubectl logs -n weather-app -l app=weather-backend --tail=50

# Frontend logs
kubectl logs -n weather-app -l app=weather-frontend --tail=50
```

### Describe Resources
```bash
kubectl describe deployment weather-backend -n weather-app
kubectl describe deployment weather-frontend -n weather-app
```

## Configuration

### Updating Environment Variables

Edit `k8s/backend-secret.yaml` for API keys:
```yaml
stringData:
  weatherapi.api.key: your-api-key-here
```

Then apply:
```bash
kubectl apply -f k8s/backend-secret.yaml
kubectl rollout restart deployment weather-backend -n weather-app
```

### Scaling

**Scale backend:**
```bash
kubectl scale deployment weather-backend --replicas=3 -n weather-app
```

**Scale frontend:**
```bash
kubectl scale deployment weather-frontend --replicas=3 -n weather-app
```

### Resource Limits

Edit the deployment files to adjust CPU/memory limits:
- `k8s/backend-deployment.yaml`
- `k8s/frontend-deployment.yaml`

## Troubleshooting

### Pods not starting
```bash
kubectl describe pod <pod-name> -n weather-app
kubectl logs <pod-name> -n weather-app
```

### Image pull errors
- Ensure images are available in the cluster
- For local clusters, load images using `minikube image load` or `kind load docker-image`
- For remote clusters, push images to a registry and update image names in deployments

### Service not accessible
- Check service endpoints: `kubectl get endpoints -n weather-app`
- Verify service selectors match pod labels
- Check network policies if enabled

### CORS errors
Update the CORS configuration in `k8s/backend-configmap.yaml` to include your frontend URL.

## Using a Container Registry

If deploying to a remote Kubernetes cluster, push images to a registry:

```bash
# Tag images
docker tag cocd-weather-backend:latest your-registry/cocd-weather-backend:latest
docker tag cocd-weather-frontend:latest your-registry/cocd-weather-frontend:latest

# Push images
docker push your-registry/cocd-weather-backend:latest
docker push your-registry/cocd-weather-frontend:latest
```

Then update the image names in:
- `k8s/backend-deployment.yaml`
- `k8s/frontend-deployment.yaml`

Change:
```yaml
image: cocd-weather-backend:latest
```
To:
```yaml
image: your-registry/cocd-weather-backend:latest
imagePullPolicy: Always
```

## Ansible Variables

You can customize deployment by setting variables:

```bash
ansible-playbook playbook-k8s-deploy.yml \
  -e "app_namespace=my-weather-app" \
  -e "image_tag=v1.0.0"
```

## Cleanup

### Using Ansible
```bash
cd ansible
ansible-playbook playbook-k8s-undeploy.yml
```

### Using kubectl
```bash
kubectl delete namespace weather-app
```

## Architecture

The deployment includes:
- **Namespace**: `weather-app` - isolates all resources
- **Backend Deployment**: 2 replicas of Spring Boot app
- **Backend Service**: ClusterIP service on port 9090
- **Frontend Deployment**: 2 replicas of React app with Nginx
- **Frontend Service**: LoadBalancer service on port 80
- **Ingress**: Optional ingress for external access
- **ConfigMap**: Backend configuration
- **Secret**: API keys and sensitive data

## Security Notes

1. **Secrets**: The API key is stored in `backend-secret.yaml`. In production:
   - Use a secrets management system (HashiCorp Vault, AWS Secrets Manager, etc.)
   - Never commit secrets to version control
   - Use sealed-secrets or external-secrets operators

2. **Image Security**: 
   - Scan images for vulnerabilities
   - Use private registries
   - Implement image pull policies

3. **Network Policies**: Consider adding network policies to restrict pod-to-pod communication

4. **RBAC**: Configure proper role-based access control for service accounts

