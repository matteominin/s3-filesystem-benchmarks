#!/bin/bash
helm repo add rustfs https://charts.rustfs.com
helm repo update
helm install rustfs rustfs/rustfs -n rustfs --create-namespace \
  --set mode.standalone.enabled=true \
  --set mode.distributed.enabled=false \
  --set-string secret.rustfs.access_key="$RUSTFS_ACCESS_KEY" \
  --set-string secret.rustfs.secret_key="$RUSTFS_SECRET_KEY" \
  --set secret.allowInsecureDefaults=true \
  --set storageclass.name=standard