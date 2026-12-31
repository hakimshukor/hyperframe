#!/usr/bin/env python3
"""Wait for the newest hyperframe Actions run to finish (bounded)."""
import json
import os
import sys
import time
import urllib.request

TOKEN = os.environ["GITHUB_MCP_TOKEN"]
API = "https://api.github.com/repos/hakimshukor/hyperframe"


def get(url):
    r = urllib.request.Request(url)
    r.add_header("Authorization", "Bearer " + TOKEN)
    r.add_header("Accept", "application/vnd.github+json")
    with urllib.request.urlopen(r) as resp:
        return json.loads(resp.read())


budget = int(sys.argv[1]) if len(sys.argv) > 1 else 520
runs = get(f"{API}/actions/runs?per_page=3").get("workflow_runs", [])
rid = runs[0]["id"]
start = time.time()
last = ""
while time.time() - start < budget:
    r = get(f"{API}/actions/runs/{rid}")
    line = f"{r['status']} / {r['conclusion']}"
    if line != last:
        print(time.strftime("%H:%M:%S"), rid, r["name"], line, flush=True)
        last = line
    if r["status"] == "completed":
        jobs = get(f"{API}/actions/runs/{rid}/jobs").get("jobs", [])
        for j in jobs:
            steps = [f"{s['name']}={s['conclusion']}" for s in j.get("steps", [])
                     if s.get("conclusion") not in (None, "skipped", "success")]
            print("  job:", j["name"], j["status"], j["conclusion"], steps)
        break
    time.sleep(20)
