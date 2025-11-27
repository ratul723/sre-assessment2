# Prometheus Metrics & Grafana Dashboard Implementation

## Summary

Successfully implemented Prometheus metrics collection and Grafana dashboard visualization for the advanced-app application.

## Changes Made

### 1. Application Changes (`app/server.go`)

Added Prometheus client library and exposed metrics:

- **http_requests_total**: Counter for total HTTP requests (labeled by method, endpoint, status)
- **http_request_duration_seconds**: Histogram for request duration
- **http_requests_in_flight**: Gauge for current requests being processed
- **app_request_counter**: Gauge for application's internal counter value

**Metrics Endpoint**: `/metrics` (standard Prometheus format)

### 2. Kubernetes Deployment Updates

Updated `k8s/deployment.yaml` to include Prometheus annotations:
```yaml
annotations:
  prometheus.io/scrape: "true"
  prometheus.io/port: "8080"
  prometheus.io/path: "/metrics"
```

### 3. Prometheus Deployment

Created `k8s/monitoring/prometheus-deployment.yaml` with:
- ServiceAccount with RBAC permissions
- ConfigMap for Prometheus configuration
- Deployment with proper resource limits
- Service for accessing Prometheus UI
- Auto-discovery of pods with `app=advanced` label

### 4. Grafana Deployment

Created `k8s/monitoring/grafana-deployment.yaml` with:
- ConfigMap for Prometheus datasource
- Deployment with resource limits
- Service for accessing Grafana UI
- Auto-provisioned dashboard

### 5. Grafana Dashboard

Created comprehensive dashboard (`monitoring/grafana/dashboards/app-dashboard.json`) with 6 panels:
1. HTTP Requests Total (rate by endpoint and status)
2. HTTP Request Duration (p95, p50 percentiles)
3. Requests In Flight
4. Application Request Counter
5. HTTP Status Codes (pie chart)
6. Request Rate by Endpoint

## Deployment Instructions

### Quick Deploy

```bash
# Deploy monitoring stack
kubectl apply -f k8s/monitoring/

# Verify
kubectl get pods -l 'app in (prometheus,grafana)'

# Access Prometheus
kubectl port-forward svc/prometheus 9090:9090

# Access Grafana
kubectl port-forward svc/grafana 3000:3000
# Login: admin/admin
```

### Verify Metrics

```bash
# Check application metrics endpoint
kubectl port-forward svc/test2-app-service 8080:80
curl http://localhost:8080/metrics

# Check Prometheus targets
# Open http://localhost:9090 → Status → Targets
```

## Metrics Available

### HTTP Metrics
- `http_requests_total{method, endpoint, status}` - Total requests
- `http_request_duration_seconds{method, endpoint}` - Request duration histogram
- `http_requests_in_flight` - Current requests

### Application Metrics
- `app_request_counter` - Application counter value

## Example PromQL Queries

```promql
# Request rate
sum(rate(http_requests_total[5m])) by (endpoint)

# Error rate
sum(rate(http_requests_total{status=~"5.."}[5m])) by (endpoint)

# P95 latency
histogram_quantile(0.95, sum(rate(http_request_duration_seconds_bucket[5m])) by (le, endpoint))

# Requests in flight
http_requests_in_flight
```

## Files Created

```
monitoring/
├── prometheus/
│   └── prometheus.yml
├── grafana/
│   └── dashboards/
│       └── app-dashboard.json
├── README.md
└── IMPLEMENTATION.md

k8s/monitoring/
├── prometheus-deployment.yaml
├── grafana-deployment.yaml
├── grafana-dashboard-configmap.yaml
├── grafana-dashboard-provisioning.yaml
└── README.md
```

## Dependencies

### Go Module
Added to `app/go.mod`:
```
github.com/prometheus/client_golang v1.19.0
```

Run `go mod tidy` to download dependencies.

## Benefits

1. **Real-time Monitoring**: Track application performance in real-time
2. **Historical Data**: Prometheus stores metrics for analysis
3. **Visualization**: Grafana provides beautiful dashboards
4. **Alerting Ready**: Can easily add Alertmanager for alerts
5. **Standard Metrics**: Uses Prometheus standard format
6. **Auto-discovery**: Kubernetes service discovery for pods

## Next Steps

1. Add Alertmanager for alerting
2. Configure persistent storage for Prometheus
3. Set up authentication for Grafana
4. Add more custom metrics as needed
5. Create additional dashboards for specific use cases

