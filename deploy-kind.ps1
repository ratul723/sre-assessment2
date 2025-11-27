# PowerShell deployment script for Kind cluster

Write-Host "=== Kind Deployment Script ===" -ForegroundColor Green

# Check if kind is installed
if (-not (Get-Command kind -ErrorAction SilentlyContinue)) {
    Write-Host "ERROR: kind is not installed" -ForegroundColor Red
    Write-Host "Please install kind first:" -ForegroundColor Yellow
    Write-Host "  choco install kind" -ForegroundColor Cyan
    Write-Host "  OR: go install sigs.k8s.io/kind@latest" -ForegroundColor Cyan
    exit 1
}

# Check if kubectl is installed
if (-not (Get-Command kubectl -ErrorAction SilentlyContinue)) {
    Write-Host "ERROR: kubectl is not installed" -ForegroundColor Red
    exit 1
}

# Check if Docker is running
try {
    docker info | Out-Null
} catch {
    Write-Host "ERROR: Docker is not running" -ForegroundColor Red
    exit 1
}

Write-Host "1. Creating Kind cluster..." -ForegroundColor Yellow
kind create cluster --name ops-test-2
if ($LASTEXITCODE -ne 0) {
    Write-Host "Cluster may already exist, continuing..." -ForegroundColor Yellow
}

Write-Host "2. Setting kubectl context..." -ForegroundColor Yellow
kubectl cluster-info --context kind-ops-test-2

Write-Host "3. Building Docker image..." -ForegroundColor Yellow
docker build -t advanced-candidate:latest -f Dockerfile .

Write-Host "4. Loading image into Kind cluster..." -ForegroundColor Yellow
kind load docker-image advanced-candidate:latest --name ops-test-2

Write-Host "5. Deploying application..." -ForegroundColor Yellow
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl apply -f k8s/networkpolicy.yaml
kubectl apply -f k8s/hpa.yaml

Write-Host "6. Waiting for pods to be ready..." -ForegroundColor Yellow
Start-Sleep -Seconds 10
kubectl wait --for=condition=ready pod -l app=advanced --timeout=300s

Write-Host "7. Installing metrics-server for HPA..." -ForegroundColor Yellow
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
Start-Sleep -Seconds 5
kubectl patch deployment metrics-server -n kube-system --type='json' -p='[{"op": "add", "path": "/spec/template/spec/containers/0/args/-", "value": "--kubelet-insecure-tls"}]'

Write-Host "8. Deployment status:" -ForegroundColor Yellow
kubectl get pods -l app=advanced
kubectl get svc test2-app-service
kubectl get hpa advanced-hpa

Write-Host ""
Write-Host "=== Deployment Complete ===" -ForegroundColor Green
Write-Host ""
Write-Host "To access the application:" -ForegroundColor Cyan
Write-Host "  kubectl port-forward svc/test2-app-service 8080:80" -ForegroundColor White
Write-Host "  curl http://localhost:8080/" -ForegroundColor White
Write-Host ""
Write-Host "To check metrics:" -ForegroundColor Cyan
Write-Host "  kubectl port-forward svc/test2-app-service 8080:80" -ForegroundColor White
Write-Host "  curl http://localhost:8080/metrics" -ForegroundColor White
Write-Host ""
Write-Host "To deploy monitoring (optional):" -ForegroundColor Cyan
Write-Host "  kubectl apply -f k8s/monitoring/" -ForegroundColor White

