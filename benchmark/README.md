# Benchmarks

`benchmark.py` measures a mounted filesystem with `fio`. It runs inside a VM and:

1. deletes the files of a previous run and writes the dataset, about 6 GB: 10,000 files of 4 KB, 100 of 10 MB, and 5 of 1 GB;
2. runs the three file sizes at the same time for 120 s, after a 10 s warmup, with 70% reads and 30% writes;
3. marks the idle, warmup, and workload phases in Grafana;
4. deletes the dataset.

The filesystem needs at least 6 GB free.

## Configuration

```bash
cp -n .env.grafana.example .env.grafana
```

Only `GRAFANA_TOKEN` has to be filled in. To create it, open Grafana (see `SETUP.md` in the main repository), go to **Administration > Users and access > Service accounts**, add an account with the **Editor** role, and generate a token.

To test a folder other than `/mnt/drive`, add `MOUNT_DIR="<path>"` to the same file. It must be a mount point.

## Run

From this folder, copy the files to the VM (here `vm-nfs-dittofs`) and connect to it:

```bash
kubectl virt scp --recursive . fedora@vm/vm-nfs-dittofs:/home/fedora/benchmark
kubectl virt ssh fedora@vm/vm-nfs-dittofs
```

Inside the VM:

```bash
findmnt /mnt/drive        # must show the filesystem to test
sudo dnf install -y fio python3-requests python3-dotenv
cd ~/benchmark
python3 benchmark.py
```

The VM's root disk is wiped every time the VM restarts, so copy the results back before stopping it:

```bash
kubectl virt scp --recursive fedora@vm/vm-nfs-dittofs:/home/fedora/benchmark/results .
```

## Results

Each run is saved in `results/<run-id>/`:

| File | Content |
| --- | --- |
| `prepare.json` | `fio` results of the dataset creation |
| `mixed.json` | `fio` results of the mixed workload, per file size |
| `grafana-url.txt` | Link to the dashboard for the time of the run |
| `error.txt` | Error details, only if the run failed |

The dashboard shows one component at a time or all together: select the server under test, RustFS, and the VMs.
