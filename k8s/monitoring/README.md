# Monitoring Stack Deployment

Quick reference for deploying Prometheus and Grafana.

## Quick Start

```bash
# Deploy everything
kubectl apply -f k8s/monitoring/

# Check status
kubectl get pods -l 'app in (prometheus,grafana)'
kubectl get svc prometheus grafana

# Access Prometheus
kubectl port-forward svc/prometheus 9090:9090

# Access Grafana
kubectl port-forward svc/grafana 3000:3000
# Login: admin/admin
```

## Files

- `prometheus-deployment.yaml` - Prometheus with RBAC and service discovery
- `grafana-deployment.yaml` - Grafana with Prometheus datasource
- `grafana-dashboard-configmap.yaml` - Auto-provisioned dashboard

## Notes

- Prometheus auto-discovers pods with label `app=advanced`
- Application must have Prometheus annotations (already in deployment.yaml)
- Dashboard is automatically provisioned in Grafana

