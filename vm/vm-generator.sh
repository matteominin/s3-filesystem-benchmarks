#!/bin/bash
source .env.vm

echo "$VM_PASSWORD" > /tmp/vm_password.txt

virtctl create vm \
  --name="$NAME" \
  --memory=2Gi \
  --user="$VM_USER" \
  --volume-containerdisk="src:$VM_IMG" \
  --termination-grace-period=0 \
  --password-file="/tmp/vm_password.txt" \
  --ssh-key="$(cat ~/.ssh/kubevirt.pub)"
| kubectl patch --local -f - --type=merge -o yaml -p '{
  "spec": {
    "template": {
      "spec": {
        "domain": {
          "devices": {
            "interfaces": [
              {
                "name": "default",
                "model": "virtio",
                "masquerade": {}
              }
            ]
          }
        },
        "networks": [
          {
            "name": "default",
            "pod": {}
          }
        ]
      }
    }
  }
}'

rm /tmp/vm_password.txt