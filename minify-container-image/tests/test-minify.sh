#!/bin/sh
set -eu

echo "Run test..."

dir="$(mktemp -d)"
cd "${dir}"
printf 'body {\n    color: #ff0000;\n}\n' > test.css
printf 'function add(first, second) {\n    return first + second;\n}\nconsole.log(add(1, 2));\n' > test.js
printf '<!DOCTYPE html>\n<html>\n    <body>\n        <!-- comment -->\n        <p>Test</p>\n    </body>\n</html>\n' > test.html

for file in test.css test.js test.html; do
  minify "${file}" > "${file}.min"
  if [ ! -s "${file}.min" ] || [ "$(wc -c < "${file}.min")" -ge "$(wc -c < "${file}")" ]; then
    echo "Error: ${file} was not minified. Test failed."
    exit 1
  fi
done

echo "OK: minify is working."
