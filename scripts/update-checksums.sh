#!/usr/bin/env bash
# Downloads the tools that a Dockerfile pins with a SHA-256 checksum, for both architectures, and writes the checksums into it.
# It works on the newest version of the image: run scripts/new-version.sh before it if the version of the image changed.
# Run it after a version change (Renovate raises only the version). Only the tools with another version than on main are updated,
# because the checksum of a published version must not change. With --all every tool is updated.
# The checksum has to be the one that the vendor publishes. AWS publishes none: there the download is trusted.
# It has to work with the tools of macOS too: Bash 3.2 and BSD sed.
# Usage: scripts/update-checksums.sh [--all] [terragrunt-aws|selenium-firefox]...
set -euo pipefail
cd "$(dirname "$0")/.."

all=false
if [ "${1:-}" = "--all" ]; then
    all=true
    shift
fi

WORK_DIR="$(mktemp -d)"
trap 'rm -rf "${WORK_DIR}"' EXIT

# newest <directory of the image>: the Dockerfile of its newest version
newest() {
    echo "$1/$(make --silent --no-print-directory -C "$1" newest)/Dockerfile"
}

# newest_on_main <directory of the image>: the content of the Dockerfile of its newest version, on main
newest_on_main() {
    base="$(git merge-base HEAD origin/main)"
    path="$(git ls-tree -r --name-only "${base}" -- "$1" | grep '/Dockerfile$' | sort -V | tail -n 1)"
    git show "${base}:${path}"
}

# version_of <Dockerfile> <tool>: value of ARG <tool>_VERSION
version_of() {
    sed -n "s/^ARG $2_VERSION=//p" "$1" | grep .
}

# sha256 <file>
sha256() {
    if command -v sha256sum > /dev/null; then
        sha256sum "$1"
    else
        shasum -a 256 "$1"
    fi | cut -d ' ' -f 1
}

# published <URL> <file name>: the checksum of the vendor, from a list of checksums or from the GitHub API of a release
published() {
    case "$1" in
        https://api.github.com/*)
            # the token is optional: it only raises the rate limit
            curl -fsSL --retry 3 ${GITHUB_TOKEN:+--header "Authorization: Bearer ${GITHUB_TOKEN}"} -o "${WORK_DIR}/published" "$1"
            python3 -c '
import json
import sys

assets = json.load(open(sys.argv[1], encoding="utf-8"))["assets"]
digest = next((asset.get("digest") for asset in assets if asset["name"] == sys.argv[2]), None)
if not (digest or "").startswith("sha256:"):
    sys.exit(f"[ERROR] {sys.argv[2]}: GitHub has no checksum of this file")
print(digest[len("sha256:"):])
' "${WORK_DIR}/published" "$2"
            ;;
        *)
            curl -fsSL --retry 3 -o "${WORK_DIR}/published" "$1"
            awk -v name="$2" '$2 == name || $2 == "*" name { print $1 }' "${WORK_DIR}/published" | grep .
            ;;
    esac
}

# update <Dockerfile> <tool> <amd64|arm64> <URL> [<URL of the published checksums>]
update() {
    if [ "${all}" = false ] && [ "$(version_of "$1" "$2")" = "$(version_of "${WORK_DIR}/main" "$2")" ]; then
        return
    fi
    curl -fsSL --retry 3 -o "${WORK_DIR}/file" "$4"
    sum="$(sha256 "${WORK_DIR}/file")"
    if [ -n "${5:-}" ]; then
        expected="$(published "$5" "${4##*/}")"
        if [ "${sum}" != "${expected}" ]; then
            echo "[ERROR] ${4}: the checksum is ${sum}, but the vendor published ${expected}" >&2
            exit 1
        fi
        note="as published"
    else
        note="NOT compared: the vendor publishes no checksum"
    fi
    arg="$2_SHA256_$(echo "$3" | tr '[:lower:]' '[:upper:]')"
    grep -q "^ARG ${arg}=" "$1"
    sed "s/^ARG ${arg}=.*/ARG ${arg}=${sum}/" "$1" > "${WORK_DIR}/Dockerfile"
    cat "${WORK_DIR}/Dockerfile" > "$1"
    echo "${arg} ${sum} (${note})"
}

terragrunt_aws() {
    file="$(newest terragrunt-aws-container-image)"
    newest_on_main terragrunt-aws-container-image > "${WORK_DIR}/main"
    terraform="$(version_of "${file}" TERRAFORM)"
    terragrunt="$(version_of "${file}" TERRAGRUNT)"
    tflint="$(version_of "${file}" TFLINT)"
    aws="$(version_of "${file}" AWS_CLI)"
    terraform_url="https://releases.hashicorp.com/terraform/${terraform}/terraform_${terraform}"
    terragrunt_url="https://github.com/gruntwork-io/terragrunt/releases/download/v${terragrunt}"
    tflint_url="https://github.com/terraform-linters/tflint/releases/download/v${tflint}"
    for arch in amd64 arm64; do
        aws_arch=x86_64
        [ "${arch}" = amd64 ] || aws_arch=aarch64
        update "${file}" TERRAFORM "${arch}" "${terraform_url}_linux_${arch}.zip" "${terraform_url}_SHA256SUMS"
        update "${file}" TERRAGRUNT "${arch}" "${terragrunt_url}/terragrunt_linux_${arch}" "${terragrunt_url}/SHA256SUMS"
        update "${file}" TFLINT "${arch}" "${tflint_url}/tflint_linux_${arch}.zip" "${tflint_url}/checksums.txt"
        update "${file}" AWS_CLI "${arch}" "https://awscli.amazonaws.com/awscli-exe-linux-${aws_arch}-${aws}.zip"
    done
}

selenium_firefox() {
    file="$(newest selenium-firefox-container-image)"
    newest_on_main selenium-firefox-container-image > "${WORK_DIR}/main"
    version="$(version_of "${file}" GECKODRIVER)"
    base_url="https://github.com/mozilla/geckodriver/releases/download/v${version}/geckodriver-v${version}"
    release="https://api.github.com/repos/mozilla/geckodriver/releases/tags/v${version}"
    update "${file}" GECKODRIVER amd64 "${base_url}-linux64.tar.gz" "${release}"
    update "${file}" GECKODRIVER arm64 "${base_url}-linux-aarch64.tar.gz" "${release}"
}

[ "$#" -gt 0 ] || set -- terragrunt-aws selenium-firefox
for image in "$@"; do
    case "${image}" in
        terragrunt-aws) terragrunt_aws ;;
        selenium-firefox) selenium_firefox ;;
        *) echo "No checksums in the Dockerfile of '${image}'" >&2; exit 1 ;;
    esac
done
