#!/usr/bin/env python3
"""Writes the descriptions of the images to Docker Hub.

The short description is the "Content" column of the table in README.md, the overview is the README.md of the image.

Usage: DOCKERHUB_TOKEN=<personal access token with read, write and delete permission> scripts/update_descriptions.py
       scripts/update_descriptions.py --dry-run <directory>   writes the texts into the directory, nothing is sent
"""
import json
import os
import re
import sys
import urllib.error
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ACCOUNT = "kubenoir"
API = "https://hub.docker.com/v2"
SOURCE = "https://github.com/kubenoir/container-images"
ROW = re.compile(rf"^\| \[`{ACCOUNT}/([\w.-]+)`\]\([^)]+\) \| \[[^]]+\]\(([\w.-]+)\) \| (.+?) \|$", re.M)
# limits of Docker Hub, in bytes
SHORT_LIMIT = 100
OVERVIEW_LIMIT = 25000


def overview(image, directory):
    """The README.md of the image, with links that work outside of the repository too."""
    text = (ROOT / directory / "README.md").read_text(encoding="utf-8")
    text = text.replace(f"# {directory}\n", f"# {ACCOUNT}/{image}\n", 1)
    text = re.sub(r"^- Open Docker Hub at .*$", f"- Source: {SOURCE}/tree/main/{directory}", text, flags=re.M)

    def absolute(match):
        target = ROOT / directory / match[1]
        if not target.exists():
            raise ValueError(f"{directory}/README.md: broken link: {match[1]}")
        return f"]({SOURCE}/{'tree' if target.is_dir() else 'blob'}/main/{directory}/{match[1]})"

    return re.sub(r"\]\((?!https?://|#)([^)]+)\)", absolute, text)


def descriptions():
    """{image: (short description, overview)} of every image; an error if one is missing or too long."""
    rows = ROW.findall((ROOT / "README.md").read_text(encoding="utf-8"))
    listed = {directory for _, directory, _ in rows}
    existing = {path.parent.name for path in ROOT.glob("*-container-image/Makefile")}
    if listed != existing:
        raise ValueError(f"README.md and the directories differ: {sorted(listed ^ existing)}")
    texts = {image: (short, overview(image, directory)) for image, directory, short in rows}
    for image, (short, full) in texts.items():
        if len(short.encode()) > SHORT_LIMIT or len(full.encode()) > OVERVIEW_LIMIT:
            raise ValueError(f"{image}: the description is too long")
    return texts


def request(method, path, body, token=None):
    """The JSON answer of the API."""
    headers = {"Content-Type": "application/json"}
    if token:
        headers["Authorization"] = f"Bearer {token}"
    call = urllib.request.Request(f"{API}/{path}", json.dumps(body).encode(), headers, method=method)
    with urllib.request.urlopen(call, timeout=30) as response:
        return json.load(response)


def main():
    """Returns the exit code."""
    texts = descriptions()
    if sys.argv[1:2] == ["--dry-run"] and len(sys.argv) == 3:
        for image, (short, full) in texts.items():
            Path(sys.argv[2], f"{image}.md").write_text(full, encoding="utf-8")
            print(f"{image}: {short}")
        return 0
    if sys.argv[1:] or not os.environ.get("DOCKERHUB_TOKEN"):
        print(__doc__, file=sys.stderr)
        return 2
    try:
        token = request("POST", "auth/token", {"identifier": ACCOUNT, "secret": os.environ["DOCKERHUB_TOKEN"]})["access_token"]
    except urllib.error.HTTPError as error:
        print(f"[ERROR] Login to Docker Hub: {error}", file=sys.stderr)
        return 1
    failed = False
    for image, (short, full) in texts.items():
        try:
            request("PATCH", f"repositories/{ACCOUNT}/{image}", {"description": short, "full_description": full}, token)
            print(f"[INFO] {image}: updated")
        except urllib.error.HTTPError as error:
            failed = True
            print(f"[ERROR] {image}: {error} (403: the token needs read, write and delete permission)", file=sys.stderr)
    return int(failed)


if __name__ == "__main__":
    sys.exit(main())
