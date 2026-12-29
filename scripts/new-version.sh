#!/usr/bin/env bash
# Gives a new version its own directory, after its number was changed in the Dockerfile (by Renovate or by hand).
# The old version stays in its directory, as it is on main, and Renovate does not update it any more.
# With --replace the directory is only renamed, so the old version is not built again. Its tag stays on Docker Hub.
# Usage: scripts/new-version.sh [--replace] <directory of the image>     e.g. djlint-container-image
set -euo pipefail
cd "$(dirname "$0")/.."

replace=false
if [ "${1:-}" = "--replace" ]; then
    replace=true
    shift
fi
image="${1:?the directory of the image is missing}"
image="${image%/}"
old="$(make --silent --no-print-directory -C "${image}" newest)"

# the version label of the Dockerfile, with the values of the ARG lines
new="$(python3 - "${image}/${old}/Dockerfile" <<'PYTHON'
import re
import sys

text = open(sys.argv[1], encoding="utf-8").read()
args = dict(re.findall(r"^ARG (\w+)=(\S+)$", text, re.M))
label = re.search(r'org\.opencontainers\.image\.version="([^"]+)"', text)[1]
print(re.sub(r"\$\{(\w+)\}", lambda match: args[match[1]], label))
PYTHON
)"

if [ "${new}" = "${old}" ]; then
    echo "[INFO] ${image}: the version is still ${old}, there is nothing to do"
    exit 0
fi
if [ -e "${image}/${new}" ]; then
    echo "[ERROR] ${image}/${new} exists already" >&2
    exit 1
fi

if [ "${replace}" = true ]; then
    git mv "${image}/${old}" "${image}/${new}"
else
    base="$(git merge-base HEAD origin/main)"
    git cat-file -e "${base}:${image}/${old}/Dockerfile"
    cp -R "${image}/${old}" "${image}/${new}"
    git restore --source "${base}" --staged --worktree -- "${image}/${old}"
    # the list of the frozen directories in renovate.json, without the ones that were deleted since
    python3 - "${image}/${old}" <<'PYTHON'
import json
import re
import sys
from pathlib import Path

path = Path("renovate.json")
text = path.read_text(encoding="utf-8")
line = re.compile(r'("description": "Frozen versions[^\n]*\n\s*"matchFileNames": )(\[[^\]]*\])')
frozen = [name for name in json.loads(line.search(text)[2]) if Path(name[:-3]).is_dir()]
frozen = sorted({*frozen, f"{sys.argv[1]}/**"})
path.write_text(line.sub(lambda match: match[1] + json.dumps(frozen), text), encoding="utf-8")
PYTHON
    git add renovate.json
fi
git add "${image}"
echo "[INFO] ${image}: ${old} -> ${new}. Check it with: make -C ${image}/${new} test"
