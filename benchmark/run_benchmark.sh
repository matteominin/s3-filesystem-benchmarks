#!/bin/bash
set -e
source .env.grafana

cleanup() {
    echo "Cleaning up benchmark files..."
    rm  /mnt/mydrive/*
}

trap cleanup EXIT

annotate() {
    local start=$1
    local end=$2
    local name=$3
    local type=$4

    curl -fsS -X POST "$GRAFANA_URL/api/annotations" \
        -H "Authorization: Bearer $GRAFANA_TOKEN" \
        -H "Content-Type: application/json" \
        -d "{
            \"dashboardUID\": \"$GRAFANA_DASHBOARD_ID\",
            \"time\": $start,
            \"timeEnd\": $end,
            \"tags\": [\"benchmark\", \"$RUN_ID\", \"$type\"],
            \"text\": \"$name\"
        }"

    echo
}

run_fio() {
    local name=$1
    local type=$2
    local config=$3

    echo "Running $name"

    local start=$(date +%s%3N)

    fio "$config" \
        --output="$RESULT_DIR/$name.json" \
        --output-format=json,normal || return 1

    local end=$(date +%s%3N)

    annotate "$start" "$end" "$name" "$type"
}

idle() {
    local duration=$1
    local start=$(date +%s%3N)

    sleep "$duration"

    local end=$(date +%s%3N)

    annotate "$start" "$end" "System Idle" "idle"
}

RUN_ID="run-$(date +%Y%m%d-%H%M%S)"
RESULT_DIR="results/$RUN_ID"
mkdir -p "$RESULT_DIR"

START=$(date +%s%3N)

idle 30
run_fio "small-read" "read" workloads/read/small-read.fio
idle 30

run_fio "medium-read" "read" workloads/read/medium-read.fio
idle 30

run_fio "big-read" "read" workloads/read/big-read.fio
idle 60

run_fio "small-write" "write" workloads/write/small-write.fio
idle 30

run_fio "medium-write" "write" workloads/write/medium-write.fio
idle 30

run_fio "big-write" "write" workloads/write/big-write.fio
idle 60

run_fio "mixed" "mixed" workloads/mixed/mixed.fio
idle 30

END=$(date +%s%3N)

URL="$GRAFANA_URL/d/$GRAFANA_DASHBOARD_ID?from=$START&to=$END"
echo "$URL" | tee "$RESULT_DIR/grafana-url.txt"