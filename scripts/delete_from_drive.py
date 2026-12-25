#!/usr/bin/env python3
"""Delete one or more files from Google Drive using an OAuth refresh token (stdlib only).

Env: GOOGLE_CLIENT_ID, GOOGLE_CLIENT_SECRET, GOOGLE_REFRESH_TOKEN
Arg or env: DELETE_FILE_ID  (comma-separated ids allowed; 404s are skipped)
"""
import json
import os
import sys
import urllib.error
import urllib.parse
import urllib.request


def _env(name):
    value = os.environ.get(name, "").strip()
    if not value:
        raise SystemExit(f"missing env: {name}")
    return value


def access_token():
    body = urllib.parse.urlencode({
        "client_id": _env("GOOGLE_CLIENT_ID"),
        "client_secret": _env("GOOGLE_CLIENT_SECRET"),
        "refresh_token": _env("GOOGLE_REFRESH_TOKEN"),
        "grant_type": "refresh_token",
    }).encode()
    req = urllib.request.Request("https://oauth2.googleapis.com/token", data=body)
    with urllib.request.urlopen(req, timeout=60) as resp:
        return json.load(resp)["access_token"]


def main():
    raw = (sys.argv[1] if len(sys.argv) > 1 else os.environ.get("DELETE_FILE_ID", "")).strip()
    ids = [s.strip() for s in raw.split(",") if s.strip()]
    if not ids:
        raise SystemExit("missing file id")
    token = access_token()
    for file_id in ids:
        url = f"https://www.googleapis.com/drive/v3/files/{file_id}?supportsAllDrives=true"
        req = urllib.request.Request(url, headers={"Authorization": "Bearer " + token}, method="DELETE")
        try:
            with urllib.request.urlopen(req, timeout=120) as resp:
                print(f"deleted drive file {file_id} (HTTP {resp.status})", flush=True)
        except urllib.error.HTTPError as e:
            if e.code == 404:
                print(f"skip missing drive file {file_id}", flush=True)
                continue
            raise


if __name__ == "__main__":
    main()
