# ZeroFS

## Installation

Copy `.env.zerofs.example` into `.env.zerofs` and fill in the required variables.

```shell
cp .env.zerofs.example .env.zerofs
```

Make sure the S3 credentials are configured in `../../s3/.env.s3` and the target S3 bucket exists.

Create the Kubernetes Secret using the ZeroFS configuration and S3 credentials:

```shell
bash create-secret.sh
```

The script automatically removes surrounding double quotes from environment variable values without modifying the original files.

Deploy ZeroFS by running the following commands:

```shell
kubectl apply -f configmap.yaml
kubectl apply -f deployment.yaml
kubectl apply -f service.yaml
```

## Service Ports

| Port | Description |
|------|-------------|
| `5564` | 9P endpoint |
| `2049` | NFSv3 endpoint |
| `8080` | Web management interface |