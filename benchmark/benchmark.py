import os
import time
import subprocess
import requests
import traceback

from pathlib import Path
from datetime import datetime
from dotenv import load_dotenv

load_dotenv(".env.grafana")

GRAFANA_URL = os.environ["GRAFANA_URL"]
GRAFANA_TOKEN = os.environ["GRAFANA_TOKEN"]
DASHBOARD_ID = os.environ["GRAFANA_DASHBOARD_ID"]
GRAFANA_PUBLIC_URL = os.environ.get("GRAFANA_PUBLIC_URL", "http://localhost:8080")

MOUNT_DIR = Path(os.environ.get("MOUNT_DIR", "/mnt/drive"))
# The fio workloads read it as ${MOUNT_DIR}
os.environ["MOUNT_DIR"] = str(MOUNT_DIR)

RUN_ID = datetime.now().strftime("run-%Y%m%d-%H%M%S")
RESULT_DIR = Path("results") / RUN_ID

RUNTIME = 120
WARMUP = 10
IDLE_TIME = 30

MIXED_CONFIG = "workloads/mixed.fio"
PREPARE_CONFIG = "workloads/prepare.fio"


def timestamp():
    return time.time_ns() // 1_000_000


def cleanup():
    print("Cleaning up benchmark files...")

    if not MOUNT_DIR.is_mount():
        raise RuntimeError("Benchmark filesystem is not mounted")

    for pattern in ["small.*", "medium.*", "large.*"]:
        for file in MOUNT_DIR.glob(pattern):
            if file.is_file():
                file.unlink(missing_ok=True)


def annotate(start, end, name, category):
    response = requests.post(
        f"{GRAFANA_URL}/api/annotations",
        headers={
            "Authorization": f"Bearer {GRAFANA_TOKEN}"
        },
        json={
            "dashboardUID": DASHBOARD_ID,
            "time": start,
            "timeEnd": end,
            "tags": ["benchmark", RUN_ID, category],
            "text": name
        },
        timeout=10
    )

    response.raise_for_status()

def prepare():
    print("Preparing benchmark dataset...")

    subprocess.run(
        [
            "fio",
            PREPARE_CONFIG,
            f"--output={RESULT_DIR / 'prepare.json'}",
            "--output-format=json,normal"
        ],
        check=True
    )

    print("Wait 30s")
    time.sleep(30)


def run_mixed():
    print(f"Running mixed workload for {RUNTIME}s...")
    print(f"Warmup: {WARMUP}s")

    start = timestamp()

    subprocess.run(
        [
            "fio",
            f"--runtime={RUNTIME}",
            f"--ramp_time={WARMUP}",
            MIXED_CONFIG,
            f"--output={RESULT_DIR / 'mixed.json'}",
            "--output-format=json,normal"
        ],
        check=True
    )

    end = timestamp()

    warmup_end = start + WARMUP * 1000

    annotate(
        start,
        warmup_end,
        "Warmup",
        "warmup"
    )

    annotate(
        warmup_end,
        end,
        "Mixed Workload",
        "mixed"
    )


def idle(duration):
    print(f"System idle for {duration}s...")

    start = timestamp()

    time.sleep(duration)

    end = timestamp()

    annotate(start, end, "System Idle", "idle")


def save_grafana_url(start, end):
    url = (
        f"{GRAFANA_PUBLIC_URL}/d/{DASHBOARD_ID}"
        f"?from={start}&to={end}"
    )

    (RESULT_DIR / "grafana-url.txt").write_text(url + "\n")

    print(f"Grafana: {url}")


def main():
    RESULT_DIR.mkdir(parents=True, exist_ok=False)

    try:
        if not MOUNT_DIR.is_mount():
            raise RuntimeError("Benchmark filesystem is not mounted")

        try:
            cleanup()
            prepare()

            start = timestamp()

            idle(IDLE_TIME)

            run_mixed()

            idle(IDLE_TIME)

            end = timestamp()

        finally:
            cleanup()

        save_grafana_url(start, end)

        print("Benchmark completed successfully")

    except (Exception, KeyboardInterrupt):
        (RESULT_DIR / "error.txt").write_text(
            traceback.format_exc()
        )

        print("Benchmark failed")
        raise


if __name__ == "__main__":
    main()