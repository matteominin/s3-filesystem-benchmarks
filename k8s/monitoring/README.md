# Monitoring

The monitoring playbook installs Prometheus and Grafana using the `kube-prometheus-stack` Helm chart and the provided `values.yaml`.

## Installation

Set `grafana_admin_password` in `ansible/hosts/group_vars/all/secrets.yaml` before running the site playbook. To install or update only monitoring on an existing cluster, run this command from the repository root:

```shell
ansible-playbook -i ansible/hosts/inventory.yaml ansible/monitoring/grafana.yaml
```

The playbook creates the `monitoring` namespace and installs or upgrades the `monitoring` Helm release.

## Grafana

Grafana uses an internal ClusterIP service. From the cluster host, forward it to a local port:

```shell
export KUBECONFIG=/etc/rancher/k3s/k3s.yaml
kubectl -n monitoring port-forward svc/monitoring-grafana 8080:80
```

Open `http://localhost:8080` while the port-forward is running. If the cluster host is remote, forward port 8080 over SSH to your workstation.

Log in as `admin` with the password configured in `secrets.yaml`. The playbook creates the `grafana-admin` Kubernetes Secret, which Grafana uses to initialize the admin account. If Grafana already has an admin account, change its password in Grafana. Updating the Secret alone does not rotate the existing account password.

Import the provided [dashboard.json](dashboard.json) through the Grafana UI.
