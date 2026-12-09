#!/bin/bash
mountpoint -q /mnt/mydrive || exit 1
mkdir -p out

fio write.fio --output-format=normal,json --output=out/write.json
fio read.fio --output-format=normal,json --output=out/read.json
fio mixed.fio --output-format=normal,json --output=out/mixed.json

rm -rf /mnt/mydrive/*