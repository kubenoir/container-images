#!/usr/bin/env bash
# Downloads the tools that a Dockerfile pins with a SHA-256 checksum, for both architectures, and writes the checksums into it.
# It works on the newest version of the image: run scripts/new-version.sh before it if the version of the image changed.
# Run it after a version change (Renovate raises only the version). It trusts what it downloads: compare the result with the
# checksums of the vendor if in doubt.
# Usage: scripts/update-checksums.sh [terragrunt-aws|selenium-firefox]...
set -euo pipefail
cd "$(dirname "$0")/.."

WORK_DIR="$(mktemp -d)"
trap 'rm -rf "${WORK_DIR}"' EXIT

# newest <directory of the image>: the Dockerfile of its newest version
newest() {
    echo "$1/$(make --silent --no-print-directory -C "$1" newest)/Dockerfile"
}

# version_of <Dockerfile> <tool>: value of ARG <tool>_VERSION
version_of() {
    sed -n "s/^ARG $2_VERSION=//p" "$1" | grep .
}

# update <Dockerfile> <tool> <AMD64|ARM64> <URL>
update() {
    curl -fsSL --retry 3 -o "${WORK_DIR}/file" "$4"
    sum="$(sha256sum "${WORK_DIR}/file" | cut -d ' ' -f 1)"
    grep -q "^ARG $2_SHA256_$3=" "$1"
    sed -i "s/^ARG $2_SHA256_$3=.*/ARG $2_SHA256_$3=${sum}/" "$1"
    echo "$2 $3 ${sum}"
}

terragrunt_aws() {
    file="$(newest terragrunt-aws-container-image)"
    terraform="$(version_of "${file}" TERRAFORM)"
    terragrunt="$(version_of "${file}" TERRAGRUNT)"
    tflint="$(version_of "${file}" TFLINT)"
    aws="$(version_of "${file}" AWS_CLI)"
    for arch in amd64 arm64; do
        aws_arch=x86_64
        [ "${arch}" = amd64 ] || aws_arch=aarch64
        update "${file}" TERRAFORM "${arch^^}" "https://releases.hashicorp.com/terraform/${terraform}/terraform_${terraform}_linux_${arch}.zip"
        update "${file}" TERRAGRUNT "${arch^^}" "https://github.com/gruntwork-io/terragrunt/releases/download/v${terragrunt}/terragrunt_linux_${arch}"
        update "${file}" TFLINT "${arch^^}" "https://github.com/terraform-linters/tflint/releases/download/v${tflint}/tflint_linux_${arch}.zip"
        update "${file}" AWS_CLI "${arch^^}" "https://awscli.amazonaws.com/awscli-exe-linux-${aws_arch}-${aws}.zip"
    done
}

selenium_firefox() {
    file="$(newest selenium-firefox-container-image)"
    version="$(version_of "${file}" GECKODRIVER)"
    base="https://github.com/mozilla/geckodriver/releases/download/v${version}/geckodriver-v${version}"
    update "${file}" GECKODRIVER AMD64 "${base}-linux64.tar.gz"
    update "${file}" GECKODRIVER ARM64 "${base}-linux-aarch64.tar.gz"
}

[ "$#" -gt 0 ] || set -- terragrunt-aws selenium-firefox
for image in "$@"; do
    case "${image}" in
        terragrunt-aws) terragrunt_aws ;;
        selenium-firefox) selenium_firefox ;;
        *) echo "No checksums in the Dockerfile of '${image}'" >&2; exit 1 ;;
    esac
done
