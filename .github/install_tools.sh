#!/usr/bin/env bash
# Downloads fixed versions of the check tools for Linux x86_64 and verifies their SHA-256.
# Usage: .github/install_tools.sh <directory> <tool>...
# Tools: shellcheck actionlint gitleaks lychee
set -euo pipefail

# install_tool <tool> <path of the archive on github.com> <SHA-256> <path of the program in the archive>
install_tool() {
    curl -fsSL --proto '=https' --retry 3 --retry-all-errors -o "${work}/$1.tar.gz" "https://github.com/$2"
    echo "$3  ${work}/$1.tar.gz" | sha256sum --check --quiet
    mkdir "${work}/$1"
    tar -xzf "${work}/$1.tar.gz" -C "${work}/$1"
    install -m 755 "${work}/$1/$4" "${directory}/$1"
    echo "[INFO] Installed $1"
}

if [ "$#" -lt 2 ]; then
    echo "Usage: .github/install_tools.sh <directory> <tool>..." >&2
    exit 2
fi
mkdir -p "$1"
directory="$(cd "$1" && pwd)"
shift
work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT

for tool in "$@"; do
    case "${tool}" in
        shellcheck)
            install_tool "${tool}" koalaman/shellcheck/releases/download/v0.12.0/shellcheck-v0.12.0.linux.x86_64.tar.gz \
                11b3672390576d2dc9d7172d52d51a90f917100b07e0f840a1a96bcc6bc9294e shellcheck-v0.12.0/shellcheck
            ;;
        actionlint)
            install_tool "${tool}" rhysd/actionlint/releases/download/v1.7.12/actionlint_1.7.12_linux_amd64.tar.gz \
                8aca8db96f1b94770f1b0d72b6dddcb1ebb8123cb3712530b08cc387b349a3d8 actionlint
            ;;
        gitleaks)
            install_tool "${tool}" gitleaks/gitleaks/releases/download/v8.30.1/gitleaks_8.30.1_linux_x64.tar.gz \
                551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb gitleaks
            ;;
        lychee)
            install_tool "${tool}" lycheeverse/lychee/releases/download/lychee-v0.24.2/lychee-x86_64-unknown-linux-gnu.tar.gz \
                1f4e0ef7f6554a6ed33dd7ac144fb2e1bbed98598e7af973042fc5cd43951c9a lychee-x86_64-unknown-linux-gnu/lychee
            ;;
        *)
            echo "[ERROR] Unknown tool: ${tool}" >&2
            exit 2
            ;;
    esac
done
