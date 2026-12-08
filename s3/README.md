# RustFS

## Installation
Before installation: 
- Make sure [helm](https://helm.sh/docs/intro/install/) is installed
- Change `RUSTFS_ACCESS_KEY`and `RUSTFS_SECRET_KEY` (secret key must be at least 8 characters long)

Install RustFS and configure the S3 credentials by running the following command:
```shell
chmod +x rustfs.sh
RUSTFS_ACCESS_KEY="<access-key>" RUSTFS_SECRET_KEY="<secret-key>" rustfs.sh
```

## Service Ports

| Port | Description |
|------|-------------|
| `9000` | S3 API endpoint |
| `9001` | Web management console |