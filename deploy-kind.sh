#!/bin/bash

# Deployment script for Kind cluster

set -e

echo "=== Kind Deployment Script ==="

# Check if kind is installed
if ! command -v kind &> /dev/null; then
    echo "ERROR: kind is not installed"
    echo "Please install kind first:"
    echo "  Windows: choco install kind"
    echo "  Linux/Mac: curl -Lo ./kind https://kind.sigs.k8s.io/dl/v0.20.0/kind-linux-amd64 && chmod +x ./kind"
    exit 1
fi

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    echo "ERROR: kubectl is not installed"
    exit 1
fi

# Check if Docker is running
if ! docker info &> /dev/null; then
    echo "ERROR: Docker is not running"
    exit 1
fi

echo "1. Creating Kind cluster..."
kind create cluster --name ops-test-2 || echo "Cluster may already exist"

echo "2. Setting kubectl context..."
kubectl cluster-info --context kind-ops-test-2

echo "3. Building Docker image..."
docker build -t advanced-candidate:latest -f Dockerfile .

echo "4. Loading image into Kind cluster..."
kind load docker-image advanced-candidate:latest --name ops-test-2

echo "5. Deploying application..."
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl apply -f k8s/networkpolicy.yaml
kubectl apply -f k8s/hpa.yaml

echo "6. Waiting for pods to be ready..."
kubectl wait --for=condition=ready pod -l app=advanced --timeout=300s || true

echo "7. Installing metrics-server for HPA..."
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
kubectl patch deployment metrics-server -n kube-system --type='json' -p='[{"op": "add", "path": "/spec/template/spec/containers/0/args/-", "value": "--kubelet-insecure-tls"}]' || true

echo "8. Deployment status:"
kubectl get pods -l app=advanced
kubectl get svc test2-app-service
kubectl get hpa advanced-hpa

echo ""
echo "=== Deployment Complete ==="
echo ""
echo "To access the application:"
echo "  kubectl port-forward svc/test2-app-service 8080:80"
echo "  curl http://localhost:8080/"
echo ""
echo "To check metrics:"
echo "  kubectl port-forward svc/test2-app-service 8080:80"
echo "  curl http://localhost:8080/metrics"
echo ""
echo "To deploy monitoring (optional):"
echo "  kubectl apply -f k8s/monitoring/"

