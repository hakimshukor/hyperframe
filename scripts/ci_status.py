#!/usr/bin/env python3
"""Print the latest render-3benda workflow run + job status."""
import json
import os
import urllib.request

TOKEN = os.environ["GITHUB_MCP_TOKEN"]
API = "https://api.github.com/repos/hakimshukor/hyperframe"


def get(url):
    r = urllib.request.Request(url)
    r.add_header("Authorization", "Bearer " + TOKEN)
    r.add_header("Accept", "application/vnd.github+json")
    with urllib.request.urlopen(r) as resp:
        return json.loads(resp.read())


runs = get(f"{API}/actions/runs?per_page=5").get("workflow_runs", [])
for run in runs[:3]:
    print(run["id"], run["name"], run["head_branch"], run["status"], run["conclusion"],
          run["created_at"], run["html_url"])
if runs:
    rid = runs[0]["id"]
    jobs = get(f"{API}/actions/runs/{rid}/jobs").get("jobs", [])
    for j in jobs:
        print("   job:", j["name"], j["status"], j["conclusion"],
              [s["name"] + ":" + str(s["conclusion"]) for s in j.get("steps", [])][-4:])
