#!/bin/bash

# Weather App Deployment Script
# Supports Kubernetes, Docker Compose, and Ansible deployments

set -e

DEPLOYMENT_TYPE="${1:-k8s}"
ACTION="${2:-deploy}"
METHOD="${3:-}"

case "$DEPLOYMENT_TYPE" in
  k8s|kubernetes)
    echo "Deploying to Kubernetes..."
    cd ansible
    
    if [ "$ACTION" == "deploy" ]; then
      if [ "$METHOD" == "ansible" ] || [ -z "$METHOD" ]; then
        ansible-playbook playbook-full-deploy.yml
      else
        kubectl apply -f ../k8s/
      fi
    elif [ "$ACTION" == "undeploy" ]; then
      if [ "$METHOD" == "ansible" ] || [ -z "$METHOD" ]; then
        ansible-playbook playbook-k8s-undeploy.yml
      else
        kubectl delete -f ../k8s/
      fi
    else
      echo "Unknown action: $ACTION"
      echo "Usage: ./deploy.sh k8s [deploy|undeploy] [ansible|kubectl]"
      exit 1
    fi
    ;;
    
  docker|compose)
    echo "Deploying with Docker..."
    cd ansible
    
    if [ "$ACTION" == "deploy" ]; then
      if [ "$METHOD" == "ansible" ] || [ -z "$METHOD" ]; then
        ansible-playbook playbook-docker-deploy.yml
      elif [ "$METHOD" == "direct" ]; then
        ansible-playbook playbook-docker-direct.yml
      else
        cd ..
        docker-compose up -d --build
      fi
    elif [ "$ACTION" == "undeploy" ]; then
      if [ "$METHOD" == "ansible" ] || [ -z "$METHOD" ]; then
        ansible-playbook playbook-docker-undeploy.yml
      elif [ "$METHOD" == "direct" ]; then
        ansible-playbook playbook-docker-direct-undeploy.yml
      else
        cd ..
        docker-compose down
      fi
    else
      echo "Unknown action: $ACTION"
      echo "Usage: ./deploy.sh docker [deploy|undeploy] [ansible|direct|compose]"
      exit 1
    fi
    ;;
    
  *)
    echo "Unknown deployment type: $DEPLOYMENT_TYPE"
    echo "Usage: ./deploy.sh [k8s|docker] [deploy|undeploy] [method]"
    exit 1
    ;;
esac

