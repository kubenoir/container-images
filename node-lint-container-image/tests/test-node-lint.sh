#!/bin/sh
set -eu

echo "Run test..."

git --version

cd "$(mktemp -d)"
echo 'export default [{ rules: { "no-undef": "error" } }];' > eslint.config.mjs
echo 'const a = 1; export default a;' > good.mjs
echo 'undefinedFunction();' > bad.mjs
echo '{ "rules": { "block-no-empty": true } }' > .stylelintrc.json
echo 'a { color: red; }' > good.css
echo 'a { }' > bad.css
echo '{ "extends": ["html-validate:recommended"] }' > .htmlvalidate.json
printf '<!DOCTYPE html>\n<html lang="en">\n<head><title>Test</title></head>\n<body><p>Test</p></body>\n</html>\n' > good.html
echo '<p><div></p>' > bad.html

check() {
  tool="$1"
  extension="$2"
  "${tool}" "good.${extension}"
  if "${tool}" "bad.${extension}"; then
    echo "Error: ${tool} accepted a bad file. Test failed."
    exit 1
  fi
}

check eslint mjs
check stylelint css
check html-validate html

echo "OK: ESLint, Stylelint and html-validate are working."
