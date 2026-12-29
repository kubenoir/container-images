#!/usr/bin/env bash
# Checks the tracked files without building an image: shell scripts, JSON, YAML and Python syntax, the workflows,
# the relative links of the READMEs, and the descriptions for Docker Hub (nothing is sent there).
# Usage: scripts/lint.sh
# Needs git, python3 with PyYAML, shellcheck, actionlint and lychee.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

for program in git python3 shellcheck actionlint lychee; do
    command -v "${program}" > /dev/null || { echo "[ERROR] Missing program: ${program}" >&2; exit 2; }
done
WORK_DIR="$(mktemp -d)" || exit 1
trap 'rm -rf "${WORK_DIR}"' EXIT

failed=0
# check <description> <command>...
check() {
    echo "== $1"
    shift
    "$@" || failed=$((failed + 1))
}

# tracked <pattern>...: fills the array "files"; an empty list would silently check nothing
tracked() {
    mapfile -d '' -t files < <(git ls-files -z -- "$@")
    if [ "${#files[@]}" -eq 0 ]; then
        echo "[ERROR] No file matches: $*" >&2
        exit 1
    fi
}

# syntax <file>...
syntax() {
    python3 -I - "$@" <<'PYTHON'
import ast
import json
import sys

import yaml

failed = False
for path in sys.argv[1:]:
    try:
        with open(path, encoding="utf-8") as file:
            if path.endswith(".json"):
                json.load(file)
            elif path.endswith(".py"):
                ast.parse(file.read(), path)
            else:
                list(yaml.safe_load_all(file))
    except (ValueError, SyntaxError, yaml.YAMLError) as error:
        print(f"{path}: {error}")
        failed = True
sys.exit(failed)
PYTHON
}

tracked '*.sh'
check "shellcheck" shellcheck "${files[@]}"
tracked '*.json' '*.yml' '*.yaml' '*.py'
check "JSON, YAML and Python syntax" syntax "${files[@]}"
check "actionlint" actionlint
tracked '*.md'
check "relative links and anchors" lychee --offline --include-fragments --no-progress "${files[@]}"
check "descriptions for Docker Hub" scripts/update_descriptions.py --dry-run "${WORK_DIR}"

if [ "${failed}" -gt 0 ]; then
    echo "[ERROR] Failed checks: ${failed}" >&2
    exit 1
fi
echo "[INFO] All checks passed"
