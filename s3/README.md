# RustFS

## Installation

Before installation:

- Make sure [Helm](https://helm.sh/docs/intro/install/) is installed.
- Set `RUSTFS_ACCESS_KEY` and `RUSTFS_SECRET_KEY` (the secret key must be at least 8 characters long).
- Customize `values.yaml` if needed.

Install RustFS using the provided configuration:

```shell
RUSTFS_ACCESS_KEY="<access-key>" RUSTFS_SECRET_KEY="<secret-key>" bash rustfs.sh
```

## Configuration

Copy `.env.s3.example` to `.env.s3` and fill in the required values:

```shell
cp .env.s3.example .env.s3
```

## Service Ports

| Service | Internal Port | NodePort |
|---------|---------------|----------|
| S3 API | `9000` | `32000` |
| Web management console | `9001` | `32001` |

## Web Console

Access the RustFS console at `http://<node-ip>:32001` using the configured access key and secret key.

## Internal S3 Endpoint

Services running inside the Kubernetes cluster can access the S3 API at:

```text
http://rustfs-svc.rustfs.svc.cluster.local:9000
```