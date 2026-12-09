#!/bin/bash
kubectl create secret generic zerofs-secret \
  --from-env-file=<(sed -E 's/^([^=]+)="(.*)"$/\1=\2/' .env.zerofs) \
  --from-env-file=<(sed -E 's/^([^=]+)="(.*)"$/\1=\2/' ../../s3/.env.s3) \
  --dry-run=client -o yaml | kubectl apply -f -