#!/usr/bin/env bash
# Scans an image with Trivy. Every HIGH and CRITICAL vulnerability is listed, in the log and in the summary of the GitHub job.
# Only a CRITICAL one that already has a fix fails the scan: the others cannot be repaired here, or a rebuild repairs them.
# Exceptions: a .trivyignore file in the directory of the image, with the reason in a comment.
# Usage: TRIVY_IMAGE=<image of Trivy> scripts/scan-image.sh <image> <directory of the image>
set -euo pipefail

IMAGE="$1"
CONTEXT="$2"
: "${TRIVY_IMAGE:?is not set}"

WORK_DIR="$(mktemp -d)"
VOLUME="container-images-trivy"   # keeps the vulnerability database: it is downloaded again only when it is out of date
trap 'rm -rf "${WORK_DIR}"' EXIT

docker save --output "${WORK_DIR}/image.tar" "${IMAGE}"
chmod 0644 "${WORK_DIR}/image.tar"
chmod 0755 "${WORK_DIR}"
if [ -f "${CONTEXT}/.trivyignore" ]; then
    cp "${CONTEXT}/.trivyignore" "${WORK_DIR}/.trivyignore"
else
    touch "${WORK_DIR}/.trivyignore"
fi

# trivy_scan <argument>...
trivy_scan() {
    docker run --rm --volume "${WORK_DIR}:/scan:ro" --volume "${VOLUME}:/root/.cache" "${TRIVY_IMAGE}" \
        image --quiet --timeout 20m --input /scan/image.tar --scanners vuln --ignorefile /scan/.trivyignore "$@"
}

trivy_scan --severity HIGH,CRITICAL --format table | tee "${WORK_DIR}/report.txt"
if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
    {
        echo "<details><summary>Trivy: HIGH and CRITICAL in ${IMAGE}</summary>"
        printf '\n```text\n'
        # a summary can have 1 MiB
        head -c 900000 "${WORK_DIR}/report.txt"
        printf '\n```\n</details>\n'
    } >> "${GITHUB_STEP_SUMMARY}"
fi

if ! trivy_scan --severity CRITICAL --ignore-unfixed --exit-code 1 --format table; then
    echo "[ERROR] ${IMAGE}: CRITICAL vulnerability with a fix, or the scan failed (see above)" >&2
    exit 1
fi
echo "[INFO] ${IMAGE}: no CRITICAL vulnerability with a fix"
