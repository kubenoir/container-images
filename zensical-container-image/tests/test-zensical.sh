#!/bin/sh
set -eu

echo "Run test..."

site="$(mktemp -d)"
cd "${site}"
mkdir docs
echo "# Zensical works" > docs/index.md
printf '[project]\nsite_name = "Test"\n' > zensical.toml

zensical build
grep -q "Zensical works" site/index.html

echo "OK: zensical built the site."
