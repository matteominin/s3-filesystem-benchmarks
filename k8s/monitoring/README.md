kubectl apply -f namespace.yaml
helm install monitoring oci://ghcr.io/prometheus-community/charts/kube-prometheus-stack --namespace=monitoring --reuse-values -f values.yaml