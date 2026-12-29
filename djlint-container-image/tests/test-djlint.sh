#!/bin/sh
set -eu

echo "Run test..."

dir="$(mktemp -d)"
printf '<!DOCTYPE html>\n<html lang="en">\n    <head>\n        <title>Test</title>\n    </head>\n    <body>\n        <p>Test</p>\n    </body>\n</html>\n' > "${dir}/good.html"
printf '<img src="a.png">\n' > "${dir}/bad.html"

djlint "${dir}/good.html" --ignore "H016,H030,H031"

if djlint "${dir}/bad.html"; then
  echo "Error: djlint accepted an invalid file. Test failed."
  exit 1
fi

echo "OK: djlint is working."
