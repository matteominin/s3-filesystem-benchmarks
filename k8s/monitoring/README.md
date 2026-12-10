# Monitoring

This file describes how to install Prometheus and Grafana using the `kube-prometheus-stack` Helm chart.

## Installation

Create the monitoring namespace:

```shell
kubectl apply -f namespace.yaml
```

Install the Helm chart using the provided `values.yaml`:

```shell
helm install monitoring oci://ghcr.io/prometheus-community/charts/kube-prometheus-stack --namespace=monitoring -f values.yaml
```

## Grafana

Expose Grafana locally:

```shell
kubectl -n monitoring port-forward svc/monitoring-grafana 8080:80
```

Access Grafana at `http://localhost:8080` and import the provided `dashboard.json` through the Grafana UI.