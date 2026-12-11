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

Retrieve the automatically generated admin password:

```shell
kubectl -n monitoring get secret monitoring-grafana -o jsonpath='{.data.admin-password}' | base64 -d; echo
```

Access Grafana at `http://<node-ip>:30300` using `admin` as the username and the retrieved password.

Import the provided `dashboard.json` through the Grafana UI.