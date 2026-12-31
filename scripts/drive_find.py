#!/usr/bin/env python3
"""List the newest Drive files whose name matches a query, print id/name/size."

Usage: python3 drive_find.py <name-substring> [max]
"""
import json
import os
import sys
import urllib.parse
import urllib.request


def creds():
    cid = os.environ.get("GOOGLE_CLIENT_ID")
    sec = os.environ.get("GOOGLE_CLIENT_SECRET")
    ref = os.environ.get("GOOGLE_REFRESH_TOKEN")
    if not (cid and sec and ref):
        tok = json.load(open(os.path.expanduser("~/.hermes/google_token.json")))
        cli = json.load(open(os.path.expanduser("~/.hermes/google_client_secret.json")))
        c = cli.get("installed") or cli.get("web") or cli
        cid, sec, ref = c["client_id"], c["client_secret"], tok.get("refresh_token")
    return cid, sec, ref


def main():
    q = sys.argv[1]
    n = int(sys.argv[2]) if len(sys.argv) > 2 else 8
    cid, sec, ref = creds()
    body = urllib.parse.urlencode({"client_id": cid, "client_secret": sec,
                                   "refresh_token": ref, "grant_type": "refresh_token"}).encode()
    at = json.load(urllib.request.urlopen("https://oauth2.googleapis.com/token", body))["access_token"]
    qs = urllib.parse.urlencode({
        "q": f"name contains '{q}' and trashed = false",
        "orderBy": "createdTime desc",
        "fields": "files(id,name,size,createdTime,parents)",
        "pageSize": n,
    })
    req = urllib.request.Request("https://www.googleapis.com/drive/v3/files?" + qs,
                                 headers={"Authorization": "Bearer " + at})
    files = json.load(urllib.request.urlopen(req)).get("files", [])
    for f in files:
        print(f["id"], f["createdTime"], f.get("size"), f["name"], f.get("parents"))


if __name__ == "__main__":
    main()
