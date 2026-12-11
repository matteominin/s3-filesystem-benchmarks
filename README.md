# s3-filesystem-benchmarks

Benchmark S3-backed filesystems with `fio`.

[Setup](#setup) · [What gets installed](#what-gets-installed) · [Deploy the benchmark VM](#deploy-the-benchmark-vm) · [Ports and access](#ports-and-access)

## Setup

Run from the repository root on an x86-64 Debian or Ubuntu host with sudo, internet access and KVM support. The [inventory](ansible/hosts/inventory.yaml) targets `localhost`, so Ansible installs everything on the machine where you run it.

### Install Ansible

```shell
sudo apt install pipx
```

Open a new shell in the repository root, then install Ansible and the Kubernetes collection.

```shell
pipx install --include-deps ansible
pipx ensurepath
```

### Configure secrets

```shell
cp -n ansible/exampls/secrets.example.yaml ansible/hosts/group_vars/all/secrets.yaml
```

Fill in `rustfs_username`, `rustfs_password`, `s3_access_key`, `s3_secret_key`, `zerofs_password`, `dittofs_admin_password`, `dittofs_jwt_signing_key` and `grafana_admin_password` in the copied file. If you already have a secrets file, add the DittoFS credentials and Grafana password to it. The [group variables](ansible/hosts/group_vars/all/vars.yaml) also define the S3 endpoint and bucket name.

### Run the site playbook

```shell
ansible-playbook -i ansible/hosts/inventory.yaml ansible/site.yaml
```

## What gets installed

The [site playbook](ansible/site.yaml) runs these steps in order.

| Step | Component  | What the playbook does                                                                                  |
| ---- | ---------- | ------------------------------------------------------------------------------------------------------- |
| 1    | K3s        | Installs the Kubernetes server and the Python Kubernetes client.                                        |
| 2    | Helm       | Installs Helm and the Helm Diff plugin.                                                                 |
| 3    | KubeVirt   | Installs the operator, creates the KubeVirt resource and installs `virtctl`.                          |
| 4    | RustFS     | Deploys standalone S3 storage, creates the benchmark service account and creates the configured bucket. |
| 5    | ZeroFS     | Configures the S3 credentials and deploys ZeroFS in the `zerofs` namespace.                           |
| 6    | DittoFS | Deploys the operator and configures the NFS export backed by a dedicated RustFS bucket. |
| 7    | Monitoring | Installs Prometheus and Grafana and configures the initial Grafana admin password.                      |

## Deploy the benchmark VM

After the site playbook finishes, run the [VM playbook](ansible/vms/fedora-zerofs-9p.yaml) from the repository root.

```shell
ansible-playbook -i ansible/hosts/inventory.yaml ansible/vms/fedora-zerofs-9p.yaml
```

The playbook starts the Fedora VM `zerofs-9p` in the `benchmarks` namespace. Cloud-init mounts ZeroFS at `/mnt/mydrive`.

## Ports and access

On the cluster host, point `kubectl` and `virtctl` at the K3s kubeconfig.

```shell
export KUBECONFIG=/etc/rancher/k3s/k3s.yaml
```

| Component         | Port                    | Where to access it                                                                                                            |
| ----------------- | ----------------------- | ----------------------------------------------------------------------------------------------------------------------------- |
| Kubernetes API    | `6443/TCP`            | `https://127.0.0.1:6443` from the cluster host using the kubeconfig above.                                                  |
| Traefik           | `80/TCP`, `443/TCP` | K3s defaults reserve these node ports for HTTP and HTTPS ingress. An application needs an Ingress route to be reachable here. |
| RustFS S3 API     | `9000/TCP`            | Inside the cluster at `http://rustfs-svc.rustfs.svc.cluster.local:9000`. Use the port-forward below for local access.       |
| ZeroFS 9P         | `5564/TCP`            | Inside the cluster through `zerofs-svc.zerofs.svc.cluster.local`. The Fedora VM uses this endpoint.                         |
| ZeroFS NFS        | `2049/TCP`            | Inside the cluster through the same ZeroFS service.                                                                           |
| ZeroFS web port   | `8080/TCP`            | Declared on the internal ZeroFS service. A port declaration alone does not provide a web UI.                                  |
| DittoFS NFS | `12049/TCP` (ClusterIP) | Mount `ditto-server-adapter-nfs.dittofs.svc.cluster.local:/export` from inside the cluster. |
| DittoFS API | `8080/TCP` (ClusterIP) | Internal management API. See the [DittoFS guide](k8s/dittofs/README.md) for access and setup. |
| Fedora VM console | Kubernetes API          | Run `virtctl -n benchmarks console zerofs-9p` from the cluster host.                                                        |

The [monitoring guide](k8s/monitoring/README.md) shows how to reach Grafana at `http://localhost:8080` using a port-forward and how to rerun the monitoring playbook on its own.
