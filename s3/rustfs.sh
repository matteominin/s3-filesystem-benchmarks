#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

helm repo add rustfs https://charts.rustfs.com
helm repo update

helm upgrade --install rustfs rustfs/rustfs \
  -n rustfs --create-namespace \
  -f values.yaml \
  --set-string secret.rustfs.access_key="$RUSTFS_ACCESS_KEY" \
  --set-string secret.rustfs.secret_key="$RUSTFS_SECRET_KEY"