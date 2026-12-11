# s3-filesystem-benchmarks

Benchmark different implementations of S3 bucket mounted as filesystem using `fio`. 

## Setup

Run from the repository root on an x86-64 Debian or Ubuntu host, Ansible, and sudo access. The [inventory](ansible/hosts/inventory.yaml) targets localhost.

```shell
apt install pipx
pipx install --include-deps ansible
cp ansible/exampls/secrets.example.yaml ansible/secrets.yaml
```

Fill in `ansible/secrets.yaml`.

```shell
ansible-playbook -i ansible/hosts/inventory.yaml \
  ansible/infrastructure/k3s.yaml \
  ansible/infrastructure/helm.yaml \
  ansible/infrastructure/kubevirt.yaml \
  ansible/s3/rustfs.yaml \
  ansible/adapters/zerofs.yaml
```

## Run the benchmark

1. Set `KUBECONFIG` to `/etc/rancher/k3s/k3s.yaml` and follow the [monitoring guide](k8s/monitoring/README.md) to install Prometheus and Grafana and import the dashboard.
2. Set up `.env.grafana` as described in the [benchmark guide](benchmark/README.md) and copy the benchmark to the VM.

   ```shell
   virtctl -n benchmarks scp --identity-file="<ssh-key>" -r ./benchmark a@vm/zerofs-9p:/home/a/
   ```
3. Run the benchmark inside the VM. It runs a mixed read and write workload on `/mnt/mydrive`, annotates the run in Grafana, and saves the results in `benchmark/results/<run-id>/`.
