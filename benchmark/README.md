# Benchmarks

The benchmarks evaluate filesystem performance using `fio` with concurrent mixed I/O workloads on small, medium and large files.

## Configuration

Copy `.env.grafana.example` into `.env.grafana` and fill:

```shell
cp .env.grafana.example .env.grafana
```

## Transfer

Transfer the benchmark directory to the VM:

```shell
virtctl scp --identity-file="your-ssh-key" -r ./benchmark a@vm/fedora-zerofs:/home/a/
```

## Execution

Install the required Python dependencies:

```shell
pip install -r requirements.txt
```

Make sure `fio` is installed and the filesystem is mounted at `/mnt/mydrive`, then execute:

```shell
python3 benchmark.py
```

The benchmark automatically prepares the dataset, executes the mixed workload and cleans up the generated files. Idle, warmup and workload phases are annotated in Grafana.

## Results

The benchmark results are saved in `results/<run-id>/`:

| File | Description |
|---|---|
| `prepare.json` | Dataset preparation results |
| `mixed.json` | Mixed I/O results for each file category |
| `grafana-url.txt` | Grafana dashboard URL for the benchmark |
| `error.txt` | Error details in case of failure |