# Prometheus Metrics & Grafana Dashboard

## Overview

This directory contains Prometheus and Grafana configurations for monitoring the advanced-app application.

## Components

### 1. Application Metrics

The Go application (`app/server.go`) now exposes Prometheus metrics at `/metrics` endpoint:

- **http_requests_total**: Total HTTP requests counter (by method, endpoint, status)
- **http_request_duration_seconds**: HTTP request duration histogram
- **http_requests_in_flight**: Current number of requests being processed
- **app_request_counter**: Application's internal request counter value

### 2. Prometheus Configuration

- **Location**: `monitoring/prometheus/prometheus.yml`
- **Scrape Interval**: 15 seconds
- **Targets**: 
  - `advanced-app` pods (auto-discovered via Kubernetes service discovery)
  - Prometheus itself

### 3. Grafana Dashboard

- **Location**: `monitoring/grafana/dashboards/app-dashboard.json`
- **Panels**:
  - HTTP Requests Total (rate by endpoint and status)
  - HTTP Request Duration (p95, p50 percentiles)
  - Requests In Flight
  - Application Request Counter
  - HTTP Status Codes (pie chart)
  - Request Rate by Endpoint

## Deployment

### Prerequisites

1. Kubernetes cluster (kind/minikube)
2. kubectl configured

### Step 1: Deploy Prometheus

```bash
kubectl apply -f k8s/monitoring/prometheus-deployment.yaml
```

Verify:
```bash
kubectl get pods -l app=prometheus
kubectl port-forward svc/prometheus 9090:9090
# Open http://localhost:9090
```

### Step 2: Deploy Grafana

```bash
kubectl apply -f k8s/monitoring/grafana-deployment.yaml
kubectl apply -f k8s/monitoring/grafana-dashboard-configmap.yaml
```

Verify:
```bash
kubectl get pods -l app=grafana
kubectl port-forward svc/grafana 3000:3000
# Open http://localhost:3000
# Login: admin/admin
```

### Step 3: Update Application Deployment

The deployment already includes Prometheus annotations. If deploying fresh:

```bash
kubectl apply -f k8s/deployment.yaml
```

## Accessing Metrics

### Application Metrics Endpoint

```bash
# Port forward to application
kubectl port-forward svc/test2-app-service 8080:80

# Access metrics
curl http://localhost:8080/metrics
```

### Prometheus UI

```bash
kubectl port-forward svc/prometheus 9090:9090
# Open http://localhost:9090
```

### Grafana UI

```bash
kubectl port-forward svc/grafana 3000:3000
# Open http://localhost:3000
# Default credentials: admin/admin
```

## Available Metrics

### HTTP Metrics

- `http_requests_total{method, endpoint, status}` - Total requests
- `http_request_duration_seconds{method, endpoint}` - Request duration histogram
- `http_requests_in_flight` - Current requests being processed

### Application Metrics

- `app_request_counter` - Application's internal counter value

## Example Queries

### Request Rate
```promql
sum(rate(http_requests_total[5m])) by (endpoint)
```

### Error Rate
```promql
sum(rate(http_requests_total{status=~"5.."}[5m])) by (endpoint)
```

### P95 Latency
```promql
histogram_quantile(0.95, sum(rate(http_request_duration_seconds_bucket[5m])) by (le, endpoint))
```

### Requests In Flight
```promql
http_requests_in_flight
```

## Dashboard Import

To import the dashboard in Grafana:

1. Go to Grafana UI (http://localhost:3000)
2. Login with admin/admin
3. Click "+" → "Import"
4. Upload `monitoring/grafana/dashboards/app-dashboard.json`
5. Select Prometheus as data source
6. Click "Import"

Or use the ConfigMap (auto-provisioned):
- The dashboard is automatically provisioned via ConfigMap
- Check Grafana → Dashboards → "Advanced App Metrics"

## Troubleshooting

### Prometheus not scraping metrics

1. Check pod annotations:
```bash
kubectl get pods -l app=advanced -o yaml | grep prometheus
```

2. Check Prometheus targets:
- Open Prometheus UI → Status → Targets
- Verify `advanced-app` target is UP

### Grafana can't connect to Prometheus

1. Verify Prometheus service:
```bash
kubectl get svc prometheus
```

2. Check Grafana datasource configuration:
- Grafana UI → Configuration → Data Sources
- Verify Prometheus URL: `http://prometheus:9090`

### Metrics not appearing

1. Verify application exposes metrics:
```bash
kubectl exec -it <pod-name> -- wget -qO- http://localhost:8080/metrics
```

2. Check Prometheus logs:
```bash
kubectl logs -l app=prometheus
```

## Resource Usage

### Prometheus
- CPU: 100m request, 500m limit
- Memory: 256Mi request, 1Gi limit
- Storage: 200h retention (emptyDir, consider PVC for production)

### Grafana
- CPU: 100m request, 200m limit
- Memory: 128Mi request, 256Mi limit

## Production Recommendations

1. **Persistent Storage**: Use PVC for Prometheus data retention
2. **High Availability**: Deploy Prometheus with StatefulSet
3. **Alerting**: Configure Alertmanager for alerting rules
4. **Retention**: Adjust retention based on storage capacity
5. **Security**: Use proper authentication for Grafana
6. **Resource Limits**: Adjust based on actual usage
7. **ServiceMonitor**: Use Prometheus Operator for better management

## Files Structure

```
monitoring/
├── prometheus/
│   └── prometheus.yml          # Prometheus configuration
├── grafana/
│   └── dashboards/
│       └── app-dashboard.json  # Grafana dashboard
└── README.md                   # This file

k8s/monitoring/
├── prometheus-deployment.yaml  # Prometheus K8s manifests
├── grafana-deployment.yaml     # Grafana K8s manifests
└── grafana-dashboard-configmap.yaml  # Dashboard ConfigMap
```

