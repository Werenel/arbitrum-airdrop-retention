"""Run one SQL file safely: dry run first, then run with a hard byte cap.

Usage: python sql/run_query.py sql/03_x.sql [--run] [--cap-gb 10] [--csv data/x.csv]
Without --run it only prints the dry-run size. Refuses caps above 100 GB.
"""
import argparse
import json
import os
import subprocess
import sys
import time
from pathlib import Path

PROJECT = "arb-airdrop-retention-7421"
HARD_LIMIT_GB = 100
BQ = Path(os.environ["LOCALAPPDATA"]) / "Google/Cloud SDK/google-cloud-sdk/bin/bq.cmd"


def bq(args, sql=None):
    cmd = [str(BQ), f"--project_id={PROJECT}", "--location=US", "--quiet", *args]
    return subprocess.run(cmd, input=sql, capture_output=True, text=True, encoding="utf-8")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("sql_file", type=Path)
    ap.add_argument("--run", action="store_true")
    ap.add_argument("--cap-gb", type=float)
    ap.add_argument("--csv", type=Path)
    a = ap.parse_args()
    sql = a.sql_file.read_text(encoding="utf-8")

    r = bq(["--format=json", "query", "--use_legacy_sql=false", "--dry_run"], sql)
    if r.returncode:
        sys.exit(f"Dry run failed: {r.stdout}{r.stderr}")
    size = int(json.loads(r.stdout)["statistics"]["query"]["totalBytesProcessed"])
    print(f"{a.sql_file.name}: dry run {size / 1e9:.2f} GB")
    if not a.run:
        return
    if not a.cap_gb or a.cap_gb > HARD_LIMIT_GB:
        sys.exit("--run needs --cap-gb between 0 and 100")
    if size > a.cap_gb * 1e9:
        sys.exit(f"Over the {a.cap_gb} GB cap, not run")

    job = f"{a.sql_file.stem}_{int(time.time())}"
    r = bq(["--format=csv", "query", "--use_legacy_sql=false", "--max_rows=100000",
            f"--maximum_bytes_billed={int(a.cap_gb * 1e9)}", f"--job_id={job}"], sql)
    if r.returncode:
        sys.exit(f"Query failed: {r.stdout}{r.stderr}")
    out = "\n".join(line for line in r.stdout.splitlines() if line.strip()) + "\n"
    if a.csv:
        a.csv.write_text(out, encoding="utf-8", newline="\n")
        print(f"saved {a.csv}")
    print(out[:4000])
    stats = json.loads(bq(["--format=json", "show", "-j", job]).stdout)["statistics"]["query"]
    print(f"billed {int(stats['totalBytesBilled']) / 1e9:.2f} GB, job {job}")


if __name__ == "__main__":
    main()
