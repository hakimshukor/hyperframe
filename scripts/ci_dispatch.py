#!/usr/bin/env python3
"""Dispatch render-3benda (preview720p30) and print the new run id."""
import json
import os
import sys
import time
import urllib.request

TOKEN = os.environ["GITHUB_MCP_TOKEN"]
REPO = "hakimshukor/hyperframe"
API = f"https://api.github.com/repos/{REPO}"
MODE = sys.argv[1] if len(sys.argv) > 1 else "preview720p30"


def req(method, url, body=None):
    data = json.dumps(body).encode() if body is not None else None
    r = urllib.request.Request(url, data=data, method=method)
    r.add_header("Authorization", "Bearer " + TOKEN)
    r.add_header("Accept", "application/vnd.github+json")
    if data:
        r.add_header("Content-Type", "application/json")
    try:
        with urllib.request.urlopen(r) as resp:
            raw = resp.read()
            return resp.status, (json.loads(raw) if raw else None)
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode()[:300]


st, wfs = req("GET", f"{API}/actions/workflows")
wid = next((w["id"] for w in wfs.get("workflows", []) if w["path"].endswith("render-3benda.yml")), None)
print("workflow id:", wid)
st, out = req("POST", f"{API}/actions/workflows/{wid}/dispatches",
              {"ref": "video/3benda", "inputs": {"mode": MODE}})
print("dispatch:", st, out)
time.sleep(8)
st, runs = req("GET", f"{API}/actions/runs?per_page=2")
r = runs["workflow_runs"][0]
print("run:", r["id"], r["name"], r["status"], r["created_at"])
