#!/usr/bin/env python3
"""Push render-3benda workflow to main via the contents API, then dispatch + poll."""
import base64
import json
import os
import sys
import time
import urllib.request

TOKEN = os.environ["GITHUB_MCP_TOKEN"]
REPO = "hakimshukor/hyperframe"
WF_PATH = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
                       ".github/workflows/render-3benda.yml")
API = f"https://api.github.com/repos/{REPO}"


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
        return e.code, e.read().decode()[:400]


def main():
    content = base64.b64encode(open(WF_PATH, "rb").read()).decode()
    path = ".github/workflows/render-3benda.yml"
    status, cur = req("GET", f"{API}/contents/{path}?ref=main")
    body = {"message": "Add render-3benda workflow [skip ci]", "content": content, "branch": "main"}
    if status == 200 and isinstance(cur, dict) and cur.get("sha"):
        body["sha"] = cur["sha"]
    st, out = req("PUT", f"{API}/contents/{path}", body)
    print("put workflow:", st, (out.get("content", {}).get("sha") if isinstance(out, dict) else out))
    if st not in (200, 201):
        sys.exit(1)

    st, out = req("POST", f"{API}/actions/workflows/render-3benda.yml/dispatches",
                  {"ref": "video/3benda", "inputs": {"mode": "preview720p30"}})
    print("dispatch by name:", st)
    if st != 204:
        st2, wfs = req("GET", f"{API}/actions/workflows")
        wid = None
        for w in (wfs.get("workflows") or []) if isinstance(wfs, dict) else []:
            if w.get("path", "").endswith("render-3benda.yml"):
                wid = w.get("id")
        print("workflow id:", wid)
        st, out = req("POST", f"{API}/actions/workflows/{wid}/dispatches",
                      {"ref": "video/3benda", "inputs": {"mode": "preview720p30"}})
        print("dispatch by id:", st, out)
        if st != 204:
            sys.exit(1)

    time.sleep(12)
    st, runs = req("GET", f"{API}/actions/runs?branch=video/3benda&per_page=3")
    run = (runs.get("workflow_runs") or [{}])[0] if isinstance(runs, dict) else {}
    rid = run.get("id")
    print("run:", rid, run.get("name"), run.get("status"), run.get("html_url"))
    if not rid:
        return
    deadline = time.time() + 540
    last = ""
    while time.time() < deadline:
        st, r2 = req("GET", f"{API}/actions/runs/{rid}")
        line = f"{r2.get('status')} / {r2.get('conclusion')}"
        if line != last:
            print(time.strftime("%H:%M:%S"), line, flush=True)
            last = line
        if r2.get("status") == "completed":
            st, jobs = req("GET", f"{API}/actions/runs/{rid}/jobs")
            for j in (jobs.get("jobs") or []):
                print(" job:", j.get("name"), j.get("status"), j.get("conclusion"))
            break
        time.sleep(20)


if __name__ == "__main__":
    main()
