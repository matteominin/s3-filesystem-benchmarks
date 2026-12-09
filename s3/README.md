# RustFS

## Installation
Before installation: 
- Make sure [helm](https://helm.sh/docs/intro/install/) is installed
- Change `RUSTFS_ACCESS_KEY`and `RUSTFS_SECRET_KEY` (secret key must be at least 8 characters long)

Install RustFS and configure the S3 credentials by running the following command:
```shell
RUSTFS_ACCESS_KEY="<access-key>" RUSTFS_SECRET_KEY="<secret-key>" bash rustfs.sh
```

## Configuration
Copy `.env.s3.example` into `.env.s3` and fill:
```shell
cp .env.s3.example .env.s3
```

## Service Ports

| Port | Description |
|------|-------------|
| `9000` | S3 API endpoint |
| `9001` | Web management console |