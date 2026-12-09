# Benchmarks

The benchmarks evaluate filesystem performance using `fio` with sequential read, sequential write and mixed I/O workloads.

## Execution

Make sure the filesystem is mounted at `/mnt/mydrive`, then run:

```shell
bash run.sh
```

## Results

The benchmark results are saved in JSON format in `out/` dir:

| File | Workload |
|---|---|
| `write.json` | Sequential writes |
| `read.json` | Sequential reads |
| `mixed.json` | Concurrent mixed I/O |