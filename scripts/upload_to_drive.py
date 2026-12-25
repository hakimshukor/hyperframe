#!/usr/bin/env python3
"""Upload a rendered video to a Google Drive folder using an OAuth refresh token.

Env:
  GOOGLE_CLIENT_ID, GOOGLE_CLIENT_SECRET, GOOGLE_REFRESH_TOKEN
  DRIVE_FOLDER_ID   destination folder id
  FILE_PATH         local file to upload
  FILE_NAME         name in Drive (default: basename of FILE_PATH)

Stdlib only. Prints the new file id and link.
"""
import json
import mimetypes
import os
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
import uuid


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
    for attempt in range(1, 4):
        try:
            with urllib.request.urlopen(req, timeout=60) as resp:
                return json.load(resp)["access_token"]
        except urllib.error.HTTPError as e:
            detail = e.read().decode("utf-8", "replace")[:400]
            if e.code >= 500 and attempt < 3:
                time.sleep(4 * attempt)
                continue
            raise SystemExit(f"OAuth token refresh failed: HTTP {e.code} {detail}")
        except urllib.error.URLError as e:
            if attempt < 3:
                time.sleep(4 * attempt)
                continue
            raise SystemExit(f"OAuth token refresh network error: {e}")


def upload(token, path, name, folder_id):
    mime = mimetypes.guess_type(name)[0] or "application/octet-stream"
    boundary = "hf" + uuid.uuid4().hex
    metadata = json.dumps({"name": name, "parents": [folder_id]}, ensure_ascii=False).encode()
    with open(path, "rb") as fh:
        media = fh.read()
    if len(media) == 0:
        raise SystemExit(f"refusing to upload empty file: {path}")
    body = (
        f"--{boundary}\r\nContent-Type: application/json; charset=UTF-8\r\n\r\n".encode()
        + metadata
        + f"\r\n--{boundary}\r\nContent-Type: {mime}\r\n\r\n".encode()
        + media
        + f"\r\n--{boundary}--\r\n".encode()
    )
    url = (
        "https://www.googleapis.com/upload/drive/v3/files"
        "?uploadType=multipart&supportsAllDrives=true&fields=id,name,size,webViewLink"
    )
    req = urllib.request.Request(url, data=body, headers={
        "Authorization": "Bearer " + token,
        "Content-Type": f"multipart/related; boundary={boundary}",
    })
    try:
        with urllib.request.urlopen(req, timeout=600) as resp:
            return json.load(resp)
    except urllib.error.HTTPError as e:
        detail = e.read().decode("utf-8", "replace")[:500]
        raise SystemExit(f"Drive upload failed: HTTP {e.code} {detail}")


def main():
    path = _env("FILE_PATH")
    if not os.path.isfile(path):
        raise SystemExit(f"file not found: {path}")
    name = os.environ.get("FILE_NAME", "").strip() or os.path.basename(path)
    folder_id = _env("DRIVE_FOLDER_ID")
    result = upload(access_token(), path, name, folder_id)
    size_mb = os.path.getsize(path) / 1_048_576
    print(f"uploaded: {result.get('name')} ({size_mb:.1f} MB) id={result.get('id')}")
    print(result.get("webViewLink", ""))


if __name__ == "__main__":
    main()
