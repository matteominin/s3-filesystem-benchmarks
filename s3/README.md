# RustFS

## Installation

Install RustFS and configure the S3 credentials by running the following command:

```shell
RUSTFS_ACCESS_KEY="<access-key>" RUSTFS_SECRET_KEY="<secret-key>" bash install.sh
```

## Service Ports

| Port | Description |
|------|-------------|
| `9000` | S3 API endpoint |
| `9001` | Web management console |