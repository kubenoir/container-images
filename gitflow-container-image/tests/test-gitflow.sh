#!/bin/sh
set -eu

echo "Run test..."

curl --version

repo="$(mktemp -d)"
cd "${repo}"
git init -q -b main
git -c user.name=test -c user.email=test@example.com commit -q --allow-empty -m "test commit"
git tag 1.0.0
[ "$(git describe --tags)" = "1.0.0" ]

echo "OK: git and curl are working."
