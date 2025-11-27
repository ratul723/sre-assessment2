# Deployment Guide - Using Kind

## Prerequisites

### Install Kind

**Windows (PowerShell):**
```powershell
# Using Chocolatey
choco install kind

# Or using Go
go install sigs.k8s.io/kind@latest
```

**Linux/Mac:**
```bash
curl -Lo ./kind https://kind.sigs.k8s.io/dl/v0.20.0/kind-linux-amd64
chmod +x ./kind
sudo mv ./kind /usr/local/bin/kind
```

### Install kubectl

**Windows (PowerShell):**
```powershell
# Using Chocolatey
choco install kubernetes-cli
```

**Linux/Mac:**
```bash
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
chmod +x kubectl
sudo mv kubectl /usr/local/bin/
```

### Install Docker Desktop

Kind requires Docker. Install Docker Desktop from: https://www.docker.com/products/docker-desktop

## Deployment Steps

### 1. Create Kind Cluster

```bash
kind create cluster --name ops-test-2
```

Verify:
```bash
kubectl cluster-info --context kind-ops-test-2
kubectl get nodes
```

### 2. Build and Load Docker Image

Since we're using a local image, we need to build it and load it into kind:

```bash
# Build the Docker image
docker build -t advanced-candidate:latest -f Dockerfile .

# Load image into kind cluster
kind load docker-image advanced-candidate:latest --name ops-test-2
```

### 3. Deploy Application

```bash
# Deploy main application
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl apply -f k8s/networkpolicy.yaml
kubectl apply -f k8s/hpa.yaml

# Wait for pods to be ready
kubectl wait --for=condition=ready pod -l app=advanced --timeout=300s
```

### 4. Verify Deployment

```bash
# Check pods
kubectl get pods -l app=advanced

# Check service
kubectl get svc test2-app-service

# Check HPA
kubectl get hpa advanced-hpa

# Test the application
kubectl port-forward svc/test2-app-service 8080:80
curl http://localhost:8080/
curl http://localhost:8080/healthz
curl http://localhost:8080/metrics
```

### 5. Deploy Monitoring (Optional)

```bash
# Deploy Prometheus
kubectl apply -f k8s/monitoring/prometheus-deployment.yaml

# Deploy Grafana
kubectl apply -f k8s/monitoring/grafana-deployment.yaml
kubectl apply -f k8s/monitoring/grafana-dashboard-configmap.yaml
kubectl apply -f k8s/monitoring/grafana-dashboard-provisioning.yaml

# Access Prometheus
kubectl port-forward svc/prometheus 9090:9090

# Access Grafana
kubectl port-forward svc/grafana 3000:3000
# Login: admin/admin
```

### 6. Enable Metrics Server (for HPA)

```bash
# Kind doesn't include metrics-server by default
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml

# Patch metrics-server for kind (if needed)
kubectl patch deployment metrics-server -n kube-system --type='json' -p='[{"op": "add", "path": "/spec/template/spec/containers/0/args/-", "value": "--kubelet-insecure-tls"}]'
```

## Verification Checklist

- [ ] Cluster created successfully
- [ ] Docker image built and loaded
- [ ] Pods are in Ready state
- [ ] Service has endpoints
- [ ] Application responds on port 8080
- [ ] Health endpoint returns 200 OK
- [ ] Metrics endpoint is accessible
- [ ] HPA is active (if metrics-server installed)
- [ ] Prometheus can scrape metrics (if deployed)
- [ ] Grafana dashboard shows data (if deployed)

## Troubleshooting

### Pods not starting

```bash
# Check pod status
kubectl describe pod <pod-name>

# Check logs
kubectl logs <pod-name>

# Check events
kubectl get events --sort-by='.lastTimestamp'
```

### Image pull errors

```bash
# Verify image is loaded
docker images | grep advanced-candidate

# Reload image
kind load docker-image advanced-candidate:latest --name ops-test-2
```

### HPA shows unknown metrics

```bash
# Check metrics-server
kubectl get deployment metrics-server -n kube-system

# Check HPA status
kubectl describe hpa advanced-hpa
```

### Service not accessible

```bash
# Check service endpoints
kubectl get endpoints test2-app-service

# Check service selector matches pod labels
kubectl get pods -l app=advanced
kubectl get svc test2-app-service -o yaml | grep selector
```

## Cleanup

```bash
# Delete all resources
kubectl delete -f k8s/

# Delete cluster
kind delete cluster --name ops-test-2
```

## Notes

- Kind uses Docker containers as nodes
- Images must be loaded into kind cluster (not pulled from registry)
- Metrics-server needs to be installed separately for HPA
- Use port-forwarding to access services from host
