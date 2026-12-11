#!/bin/bash
set -euo pipefail
source .env.dittofs
source ../../s3/.env.s3

# Install operator
git clone https://github.com/marmos91/dittofs.git
cd dittofs/k8s/dittofs-operator
helm install dittofs-operator ./chart -n dittofs --create-namespace
cd ../../..
rm -rf dittofs/

# Install dfsctl
curl -sfL https://github.com/cubbit/dittofs/releases/download/v0.37.0/dfsctl_0.37.0_Linux_x86_64.tar.gz | tar xz
sudo mv ./dfsctl /usr/local/bin/

# apply ditto server
kubectl create -f dittofs.yaml

# setup ditto secrets
kubectl create secret generic dittofs-jwt-secret --namespace=dittofs --from-literal=jwt-signing-key="$(openssl rand -base64 32)"
kubectl create secret generic dittofs-admin-secret --namespace=dittofs --from-literal=password-hash=$DITTO_PASSWORD

# dfsctl login
dfsctl login -u admin -p $DITTO_PASSWORD

# s3 config
dfsctl store block add --name s3-content \
    --type s3 \
    --bucket tenant-1 \
    --endpoint "http://$S3_ENDPOINT_URL" \
    --access-key $S3_ACCESS_KEY \
    --secret-key $S3_SECRET_KEY \
    --region "us-east-1" \
    --config '{"allow_private_endpoint": true}'

# metadata store config
dfsctl store metadata add --name default --type badger --config '{"path":"/data/store/metadata"}'

# permissions setup
dfsctl share create --name /export --metadata default --block-store s3-content --default-permission read-write

# enable port
dfsctl adapter enable nfs
dfsctl adapter disable smb