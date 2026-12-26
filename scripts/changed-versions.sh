#!/usr/bin/env bash
# Prints the directories of the versions that have to be built after a change, one in each line.
# Usage: scripts/changed-versions.sh [<commit before the change>]
# Without a commit, or if it is not known (a new branch, a force push), these are all versions.
set -euo pipefail
cd "$(dirname "$0")/.."

base="${1:-}"
versions="$(make --silent --no-print-directory list)"

if [ -z "${base}" ] || ! git cat-file -e "${base}^{commit}" 2> /dev/null; then
    echo "${versions}"
    exit 0
fi

# --no-renames: a renamed directory is a new version
files="$(git diff --name-only --no-renames "${base}" HEAD)"

# these have an effect on every image
if grep -qE '^(Makefile|mk/.*|scripts/(changed-versions|scan-image)\.sh|\.github/workflows/(docker-images|image)\.yml)$' <<< "${files}"; then
    echo "${versions}"
    exit 0
fi

while read -r version; do
    image="${version%/*}"
    while read -r file; do
        case "${file}" in
            "${version}"/* | "${image}"/tests/* | "${image}"/Makefile)
                echo "${version}"
                break
                ;;
        esac
    done <<< "${files}"
done <<< "${versions}"
