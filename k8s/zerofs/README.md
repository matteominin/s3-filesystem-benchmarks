# ZeroFS
This explains how to configure and deploy zerofs.

## Installation

Copy `.env.zerofs.example` into `.env.zerofs` and fill in the required variables (ATTENTION: do not wrap env variables in brackets).

```shell
cp .env.zerofs.example .env.zerofs
```

Make sure the S3 credentials are configured in `../../s3/.env.s3` and the target S3 bucket exists.

Create and apply the Kubernetes Secret and Deployment using kustomize:

```shell
kubectl kustomize . --load-restrictor=LoadRestrictionsNone | kubectl apply -f -
```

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