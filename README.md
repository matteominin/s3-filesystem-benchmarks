# s3-filesystem-benchmarks

Benchmarks S3-backed filesystems with `fio` from inside KubeVirt VMs.

This branch contains only the benchmark. The cluster, the filesystem servers, the test VMs, and the monitoring are in the [main repository](https://github.com/Alby02/Polito-Crownlab-Object-Storage-MyDrive), which includes this one as the `benchmarks` submodule.

1. Set up the cluster with the main repository's `SETUP.md`.
2. Start the VM of the filesystem to test (`manifests/vm-*.yml` in the main repository). All of them mount the shared folder at `/mnt/drive`.
3. Run the benchmark in the VM: see [benchmark/README.md](benchmark/README.md).

Run one benchmark at a time, so the filesystems do not compete for the same nodes and RustFS.
